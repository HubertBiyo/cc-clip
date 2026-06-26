# cc-clip-watch.ps1
# Clipboard watcher for terminal AI CLIs (Claude Code etc.) on Windows.
# When a raw bitmap lands on the clipboard (e.g. Win+Shift+S), save it to a temp
# PNG and ALSO put that file path on the clipboard as text + file-drop, while
# keeping the original bitmap. Then Ctrl+V in the AI CLI pastes the path and the
# CLI auto-attaches the image. Other apps still receive the bitmap unchanged.
# Must run under Windows PowerShell 5.1 in -STA mode (clipboard requires STA).

# Single-instance guard
$created = $false
$mtx = New-Object System.Threading.Mutex($true, 'Global\CcClipWatcher', [ref]$created)
if (-not $created) { return }

Add-Type -AssemblyName System.Windows.Forms, System.Drawing | Out-Null

$dir = Join-Path $env:TEMP 'cc-clip'
[void][System.IO.Directory]::CreateDirectory($dir)

# Clean PNGs older than 7 days
Get-ChildItem $dir -Filter *.png -ErrorAction SilentlyContinue |
  Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-7) } |
  Remove-Item -Force -ErrorAction SilentlyContinue

$code = @'
using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Collections.Specialized;
using System.Runtime.InteropServices;
using System.Windows.Forms;

public class ClipWatcher : Form {
    [DllImport("user32.dll", SetLastError=true)]
    static extern bool AddClipboardFormatListener(IntPtr hwnd);
    [DllImport("user32.dll", SetLastError=true)]
    static extern bool RemoveClipboardFormatListener(IntPtr hwnd);
    const int WM_CLIPBOARDUPDATE = 0x031D;
    bool ignoreNext = false;
    string dir;

    public ClipWatcher(string saveDir) { dir = saveDir; }

    protected override void OnHandleCreated(EventArgs e) {
        base.OnHandleCreated(e);
        AddClipboardFormatListener(this.Handle);
    }
    // never show the window
    protected override void SetVisibleCore(bool value) { base.SetVisibleCore(false); }

    protected override void WndProc(ref Message m) {
        if (m.Msg == WM_CLIPBOARDUPDATE) OnClip();
        base.WndProc(ref m);
    }

    void OnClip() {
        if (ignoreNext) { ignoreNext = false; return; }
        try {
            if (!Clipboard.ContainsImage()) return;
            // already augmented by us? (our path text present) -> skip to avoid loop
            if (Clipboard.ContainsText()) {
                string t = Clipboard.GetText();
                if (t != null && t.StartsWith(dir, StringComparison.OrdinalIgnoreCase)) return;
            }
            Image img = Clipboard.GetImage();
            if (img == null) return;
            string path = Path.Combine(dir, "shot_" + DateTime.Now.ToString("yyyyMMdd_HHmmss_fff") + ".png");
            img.Save(path, ImageFormat.Png);

            DataObject d = new DataObject();
            d.SetImage(img);              // keep bitmap for other apps
            d.SetText(path);              // so Ctrl+V pastes the path
            StringCollection sc = new StringCollection(); sc.Add(path);
            d.SetFileDropList(sc);        // and a real file reference

            ignoreNext = true;
            Clipboard.SetDataObject(d, true);
        } catch { ignoreNext = false; }
    }

    protected override void OnFormClosed(FormClosedEventArgs e) {
        RemoveClipboardFormatListener(this.Handle);
        base.OnFormClosed(e);
    }
}
'@

Add-Type -TypeDefinition $code -ReferencedAssemblies System.Windows.Forms, System.Drawing

$w = New-Object ClipWatcher $dir
$null = $w.Handle   # force handle creation so the listener registers
[System.Windows.Forms.Application]::Run($w)

$mtx.GetType() | Out-Null

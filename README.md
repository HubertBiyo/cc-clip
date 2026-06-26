# cc-clip

> Paste screenshots straight into terminal AI CLIs (Claude Code & friends) on Windows.

[简体中文](README.zh-CN.md) · MIT License · Windows · no install runtime needed

On Windows, taking a screenshot with **Win+Shift+S** and pressing **Ctrl+V** in a
terminal AI CLI does **nothing** — these tools only attach images from a *file path*
on the clipboard, not the *raw bitmap* that the Snipping Tool puts there.

**cc-clip** is a tiny background watcher that fixes exactly this. The moment a bitmap
lands on the clipboard, it saves it to a temp PNG and adds that file path to the
clipboard (keeping the original bitmap, so pasting into other apps still works). Now:

```
Win+Shift+S  →  switch to your AI CLI  →  Ctrl+V
```

The CLI recognizes the pasted path and attaches it as an image. No saving files, no
copying paths by hand.

## Demo

<!-- Record a ~5s clip (e.g. with ScreenToGif): Win+Shift+S → snip → switch to
     Claude Code → Ctrl+V → image attaches. Save as docs/demo.gif, then uncomment: -->
<!-- ![cc-clip in action](docs/demo.gif) -->

_Demo gif coming soon._ See [`docs/`](docs/) for how it's recorded.

## Install

1. [Download the zip](https://github.com/HubertBiyo/cc-clip/archive/refs/heads/main.zip)
   (or `git clone`) and extract anywhere.
2. Double-click **`install.cmd`**.

That's it. It installs to `%LOCALAPPDATA%\cc-clip`, starts immediately, and runs at
logon (hidden, negligible footprint). Temp PNGs live in `%TEMP%\cc-clip` and are
auto-pruned after 7 days.

## Usage

`Win+Shift+S` to snip → switch to your AI CLI window → `Ctrl+V`.

## Uninstall

Double-click **`uninstall.cmd`** (stops the process, removes autostart, cleans files).

## How it works

A hidden WinForms window registers `AddClipboardFormatListener`. On each clipboard
update it checks for an image; if found, it writes a PNG and rebuilds the clipboard as
a `DataObject` carrying the original bitmap **plus** the file path as text and a file
reference. Windows Terminal pastes that path as text on `Ctrl+V`, and the CLI turns the
image path into an attachment.

Runs under Windows PowerShell 5.1 in `-STA` mode (the clipboard API requires STA),
launched windowless via a tiny `.vbs`.

## Notes

- **100% local.** No network, no telemetry, nothing leaves your machine.
- **Unsigned.** SmartScreen or AV may prompt on first run — choose *Run anyway*.
  Corporate-managed machines may need IT to allow it.
- **Requirements:** Windows + the built-in Windows PowerShell 5.1 (already on every
  Windows). No extra runtime to install.

## Files

| File | Role |
|------|------|
| `cc-clip-watch.ps1` | The watcher (PS 5.1 `-STA`, hidden WinForms + clipboard listener) |
| `start-hidden.vbs` | Windowless launcher (self-locating; runs the ps1 beside it) |
| `install.cmd` / `install.ps1` | Install to `%LOCALAPPDATA%`, add autostart, start now |
| `uninstall.cmd` / `uninstall.ps1` | Remove everything |

## License

[MIT](LICENSE)

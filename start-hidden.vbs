' Launch the clipboard watcher fully hidden (no console flash), STA mode.
' Self-locating: runs cc-clip-watch.ps1 sitting next to this .vbs.
Dim fso, here, ps1
Set fso = CreateObject("Scripting.FileSystemObject")
here = fso.GetParentFolderName(WScript.ScriptFullName)
ps1 = here & "\cc-clip-watch.ps1"
CreateObject("WScript.Shell").Run "powershell.exe -STA -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File """ & ps1 & """", 0, False

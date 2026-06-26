# cc-clip installer (per-user, no admin needed)
$ErrorActionPreference = 'Stop'
$src = $PSScriptRoot
$dst = Join-Path $env:LOCALAPPDATA 'cc-clip'

Write-Host "Installing cc-clip -> $dst"

# Stop a running instance, if any
Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" -ErrorAction SilentlyContinue |
  Where-Object { $_.CommandLine -like '*cc-clip-watch.ps1*' } |
  ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
Start-Sleep -Milliseconds 300

# Copy files
New-Item -ItemType Directory -Force $dst | Out-Null
Copy-Item (Join-Path $src 'cc-clip-watch.ps1') $dst -Force
Copy-Item (Join-Path $src 'start-hidden.vbs')  $dst -Force

# Autostart shortcut (runs hidden launcher at logon)
$startup = [Environment]::GetFolderPath('Startup')
$lnk = Join-Path $startup 'cc-clip-watch.lnk'
$ws = New-Object -ComObject WScript.Shell
$s = $ws.CreateShortcut($lnk)
$s.TargetPath = 'wscript.exe'
$s.Arguments  = '"' + (Join-Path $dst 'start-hidden.vbs') + '"'
$s.WorkingDirectory = $dst
$s.Description = 'Claude Code clipboard image paste helper'
$s.Save()

# Start now
Start-Process wscript.exe -ArgumentList ('"' + (Join-Path $dst 'start-hidden.vbs') + '"')

Write-Host ""
Write-Host "Done. Workflow:  Win+Shift+S  ->  switch to your AI CLI  ->  Ctrl+V"
Write-Host "Autostart enabled. To remove: run uninstall.cmd"

# cc-clip uninstaller
$ErrorActionPreference = 'SilentlyContinue'
$dst = Join-Path $env:LOCALAPPDATA 'cc-clip'
$startup = [Environment]::GetFolderPath('Startup')

Write-Host "Removing cc-clip ..."

# Stop process
Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
  Where-Object { $_.CommandLine -like '*cc-clip-watch.ps1*' } |
  ForEach-Object { Stop-Process -Id $_.ProcessId -Force }

# Remove autostart shortcut
Remove-Item (Join-Path $startup 'cc-clip-watch.lnk') -Force

# Remove installed files + temp shots
Remove-Item $dst -Recurse -Force
Remove-Item (Join-Path $env:TEMP 'cc-clip') -Recurse -Force

Write-Host "Done. cc-clip removed."

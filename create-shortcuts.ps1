$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$desktopPath = [Environment]::GetFolderPath('Desktop')
$powerShellPath = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
$shell = New-Object -ComObject WScript.Shell

function New-TeacherAssistantShortcut(
  [string]$name,
  [string]$scriptName,
  [bool]$hidden,
  [int]$iconIndex
) {
  $scriptPath = Join-Path $projectRoot $scriptName
  if (-not (Test-Path -LiteralPath $scriptPath)) {
    throw "Script file not found: $scriptPath"
  }

  $shortcutPath = Join-Path $desktopPath ($name + '.lnk')
  $shortcut = $shell.CreateShortcut($shortcutPath)
  $shortcut.TargetPath = $powerShellPath
  $windowOption = if ($hidden) { ' -WindowStyle Hidden' } else { '' }
  $shortcut.Arguments = '-NoProfile -ExecutionPolicy Bypass' + $windowOption + ' -File "' + $scriptPath + '"'
  $shortcut.WorkingDirectory = $projectRoot
  $shortcut.Description = 'Teacher Assistant chạy cục bộ trên máy này'
  $shortcut.IconLocation = (Join-Path $env:SystemRoot 'System32\shell32.dll') + ',' + $iconIndex
  $shortcut.Save()
}

New-TeacherAssistantShortcut 'Mo Teacher Assistant' 'open-app.ps1' $true 220
New-TeacherAssistantShortcut 'Dung Teacher Assistant' 'stop-app.ps1' $true 131
New-TeacherAssistantShortcut 'Doi Gemini API Key' 'set-gemini-key.ps1' $false 48
New-TeacherAssistantShortcut 'Xoa Gemini API Key' 'remove-gemini-key.ps1' $false 131

Write-Host 'Teacher Assistant shortcuts were created on the Desktop.'

$ErrorActionPreference = 'Stop'

$localDirectory = Join-Path $env:LOCALAPPDATA 'TeacherAssistant'
$statePath = Join-Path $localDirectory 'managed-server.json'
$healthUrl = 'http://127.0.0.1:4173/api/health'
$shell = New-Object -ComObject WScript.Shell

function Show-Notice([string]$message, [int]$style = 64) {
  $shell.Popup($message, 0, 'Teacher Assistant', $style) | Out-Null
}

try {
  if (-not (Test-Path -LiteralPath $statePath)) {
    Show-Notice 'No server was started by the shortcut. If you started it manually in a terminal, stop it there with Ctrl+C.' 48
    exit 0
  }

  $state = Get-Content -LiteralPath $statePath -Raw | ConvertFrom-Json
  $process = Get-Process -Id ([int]$state.processId) -ErrorAction SilentlyContinue
  if (-not $process) {
    Remove-Item -LiteralPath $statePath -Force
    Show-Notice 'The server is stopped.'
    exit 0
  }

  $processPath = $process.Path
  $startTicks = $process.StartTime.ToUniversalTime().Ticks
  $processInfo = Get-CimInstance Win32_Process -Filter "ProcessId = $([int]$state.processId)" -ErrorAction Stop
  $commandLine = [string]$processInfo.CommandLine
  $isManaged = [string]::Equals($processPath, [string]$state.executablePath, [StringComparison]::OrdinalIgnoreCase) -and
    $startTicks -eq [long]$state.startTimeUtcTicks -and
    $commandLine.IndexOf([string]$state.entryPoint, [StringComparison]::OrdinalIgnoreCase) -ge 0 -and
    $commandLine.IndexOf([string]$state.instanceMarker, [StringComparison]::Ordinal) -ge 0

  if (-not $isManaged) {
    Remove-Item -LiteralPath $statePath -Force
    Show-Notice 'The saved process does not match Teacher Assistant; it was not stopped.' 48
    exit 0
  }

  if (-not $state.shutdownToken) {
    throw 'The saved launcher state has no shutdown token. Start Teacher Assistant from the Desktop shortcut again.'
  }
  Invoke-RestMethod -Uri 'http://127.0.0.1:4173/api/local/shutdown' -Method Post -Headers @{ 'x-ta-shutdown-token' = [string]$state.shutdownToken } -TimeoutSec 3 | Out-Null
  for ($attempt = 0; $attempt -lt 40; $attempt++) {
    if (-not (Get-Process -Id $process.Id -ErrorAction SilentlyContinue)) { break }
    Start-Sleep -Milliseconds 150
  }
  if (Get-Process -Id $process.Id -ErrorAction SilentlyContinue) {
    Stop-Process -Id $process.Id -Force
  }
  Remove-Item -LiteralPath $statePath -Force -ErrorAction SilentlyContinue

  $stillResponding = $false
  try {
    $health = Invoke-RestMethod -Uri $healthUrl -TimeoutSec 2
    $stillResponding = $health.ok -eq $true -and $health.storage -eq 'sqlite'
  }
  catch {}

  if ($stillResponding) {
    Show-Notice 'The shortcut-managed server is stopped. Another server is still running on port 4173.' 48
  }
  else {
    Show-Notice 'Teacher Assistant is stopped.'
  }
}
catch {
  Show-Notice $_.Exception.Message 16
}

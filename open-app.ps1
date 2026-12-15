$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$entryPoint = Join-Path $projectRoot 'src\server\index.js'
$localDirectory = Join-Path $env:LOCALAPPDATA 'TeacherAssistant'
$keyPath = Join-Path $localDirectory 'gemini-api-key.dpapi'
$statePath = Join-Path $localDirectory 'managed-server.json'
$appUrl = 'http://127.0.0.1:4173/'
$healthUrl = 'http://127.0.0.1:4173/api/health'
$shell = New-Object -ComObject WScript.Shell
$secureKey = $null
$keyPointer = [IntPtr]::Zero
$serverProcess = $null

function Show-Notice([string]$message, [int]$style = 64) {
  $shell.Popup($message, 0, 'Teacher Assistant', $style) | Out-Null
}

function Test-AppHealth {
  try {
    $health = Invoke-RestMethod -Uri $healthUrl -TimeoutSec 2
    return $health.ok -eq $true -and $health.storage -eq 'sqlite'
  }
  catch {
    return $false
  }
}

try {
  if (Test-AppHealth) {
    Start-Process $appUrl
    exit 0
  }

  if (-not (Test-Path -LiteralPath $entryPoint)) {
    throw 'Backend source was not found in the project folder.'
  }

  $nodeCommand = Get-Command node.exe -ErrorAction Stop
  $nodePath = $nodeCommand.Source
  if (Test-Path -LiteralPath $keyPath) {
    $encryptedKey = [System.IO.File]::ReadAllText($keyPath).Trim()
    try {
      $secureKey = ConvertTo-SecureString -String $encryptedKey
    }
    catch {
      throw 'Could not decrypt the Gemini key for this Windows account. Use the Doi Gemini API Key shortcut.'
    }
    if ($secureKey.Length -gt 0) {
      $keyPointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureKey)
      $env:GEMINI_API_KEY = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($keyPointer)
    }
  }

  $instanceMarker = [Guid]::NewGuid().ToString('N')
  $shutdownToken = [Guid]::NewGuid().ToString('N') + [Guid]::NewGuid().ToString('N')
  $env:TA_SHUTDOWN_TOKEN = $shutdownToken
  $arguments = '"{0}" --launcher-id {1}' -f $entryPoint, $instanceMarker
  $serverProcess = Start-Process -FilePath $nodePath -ArgumentList $arguments -WorkingDirectory $projectRoot -WindowStyle Hidden -PassThru

  $ready = $false
  for ($attempt = 0; $attempt -lt 50; $attempt++) {
    Start-Sleep -Milliseconds 400
    if (Test-AppHealth) {
      $ready = $true
      break
    }
    if ($serverProcess.HasExited) { break }
  }

  if (-not $ready) {
    if (-not $serverProcess.HasExited) { Stop-Process -Id $serverProcess.Id -Force -ErrorAction SilentlyContinue }
    throw 'Backend did not start. Check Node.js or whether another app is using port 4173.'
  }

  [System.IO.Directory]::CreateDirectory($localDirectory) | Out-Null
  $state = [pscustomobject]@{
    processId = $serverProcess.Id
    startTimeUtcTicks = $serverProcess.StartTime.ToUniversalTime().Ticks
    executablePath = $nodePath
    entryPoint = $entryPoint
    instanceMarker = $instanceMarker
    shutdownToken = $shutdownToken
  }
  [System.IO.File]::WriteAllText($statePath, ($state | ConvertTo-Json -Compress), [System.Text.UTF8Encoding]::new($false))
  Start-Process $appUrl

  if (-not (Test-Path -LiteralPath $keyPath)) {
    Show-Notice 'The app is open. No Gemini key is saved; use the Doi Gemini API Key shortcut to enable AI comments.' 48
  }
}
catch {
  Show-Notice $_.Exception.Message 16
}
finally {
  Remove-Item Env:GEMINI_API_KEY -ErrorAction SilentlyContinue
  Remove-Item Env:TA_SHUTDOWN_TOKEN -ErrorAction SilentlyContinue
  if ($keyPointer -ne [IntPtr]::Zero) {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($keyPointer)
  }
  if ($secureKey) { $secureKey.Dispose() }
}

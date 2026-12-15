$ErrorActionPreference = 'Stop'

$keyDirectory = Join-Path $env:LOCALAPPDATA 'TeacherAssistant'
$keyPath = Join-Path $keyDirectory 'gemini-api-key.dpapi'
$secureKey = $null

try {
  $secureKey = Read-Host -Prompt 'Enter the new Gemini API key (input is hidden)' -AsSecureString
  if (-not $secureKey -or $secureKey.Length -eq 0) {
    throw 'No key was entered; the saved key was not changed.'
  }

  [System.IO.Directory]::CreateDirectory($keyDirectory) | Out-Null
  $encryptedKey = ConvertFrom-SecureString -SecureString $secureKey
  [System.IO.File]::WriteAllText($keyPath, $encryptedKey, [System.Text.UTF8Encoding]::new($false))
  Write-Host 'Gemini API key replaced and encrypted for this Windows account.'
  Read-Host -Prompt 'Press Enter to close' | Out-Null
}
finally {
  if ($secureKey) { $secureKey.Dispose() }
}

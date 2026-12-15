$ErrorActionPreference = 'Stop'

$keyDirectory = Join-Path $env:LOCALAPPDATA 'TeacherAssistant'
$keyPath = Join-Path $keyDirectory 'gemini-api-key.dpapi'
$secureKey = $null
$keyPointer = [IntPtr]::Zero

try {
  if (Test-Path -LiteralPath $keyPath) {
    $encryptedKey = [System.IO.File]::ReadAllText($keyPath).Trim()
    if (-not $encryptedKey) { throw 'The saved Gemini key file is empty. Run npm run key:set.' }
    try {
      $secureKey = ConvertTo-SecureString -String $encryptedKey
    }
    catch {
      throw 'Windows could not decrypt this saved key for the current account. Run npm run key:set to replace it.'
    }
    Write-Host 'Using the Gemini key protected for this Windows account.'
  }
  else {
    Write-Host 'No saved Gemini key found. Enter it once; it will be encrypted for this Windows account.'
    $secureKey = Read-Host -Prompt 'Gemini API key (leave blank to start without AI)' -AsSecureString
    if ($secureKey.Length -gt 0) {
      [System.IO.Directory]::CreateDirectory($keyDirectory) | Out-Null
      $encryptedKey = ConvertFrom-SecureString -SecureString $secureKey
      [System.IO.File]::WriteAllText($keyPath, $encryptedKey, [System.Text.UTF8Encoding]::new($false))
      Write-Host 'Gemini key saved encrypted outside the project. Use npm run key:set to change it.'
    }
  }

  if ($secureKey -and $secureKey.Length -gt 0) {
    $keyPointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureKey)
    $env:GEMINI_API_KEY = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($keyPointer)
  }
  npm start
}
finally {
  Remove-Item Env:GEMINI_API_KEY -ErrorAction SilentlyContinue
  if ($keyPointer -ne [IntPtr]::Zero) {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($keyPointer)
  }
  if ($secureKey) { $secureKey.Dispose() }
}

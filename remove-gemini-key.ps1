$ErrorActionPreference = 'Stop'

$keyPath = Join-Path (Join-Path $env:LOCALAPPDATA 'TeacherAssistant') 'gemini-api-key.dpapi'
if (Test-Path -LiteralPath $keyPath) {
  Remove-Item -LiteralPath $keyPath -Force
  Write-Host 'Saved Gemini API key removed from this Windows account.'
}
else {
  Write-Host 'No saved Gemini API key was found.'
}
Read-Host -Prompt 'Press Enter to close' | Out-Null

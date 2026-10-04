$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $project

$ipv4 = ipconfig | ForEach-Object {
  if ($_ -match ':\s*((?:\d{1,3}\.){3}\d{1,3})\s*$') { $Matches[1] }
} | Where-Object { $_ -notlike '127.*' -and $_ -notlike '169.254.*' } | Select-Object -First 1
if (-not $ipv4) {
  throw 'No se encontro una IPv4 de red. Conecta la PC y el telefono a la misma Wi-Fi.'
}

$env:RENTAL_BIND_HOST = '0.0.0.0'
$healthUrl = 'http://127.0.0.1:8787/health'
try {
  $health = Invoke-RestMethod -Uri $healthUrl -TimeoutSec 2
} catch {
  $dart = 'C:\flutter\bin\cache\dart-sdk\bin\dart.exe'
  if (-not (Test-Path $dart)) { throw 'No se encontro Dart en C:\flutter. Inicia el backend manualmente con dart run backend/server.dart.' }
  Start-Process -FilePath $dart -ArgumentList 'backend/server.dart' -WorkingDirectory $project -WindowStyle Hidden | Out-Null
  Start-Sleep -Seconds 2
  $health = Invoke-RestMethod -Uri $healthUrl -TimeoutSec 5
}

Write-Host "Backend listo. Iniciando Flutter para http://${ipv4}:8787"
flutter run --dart-define="API_BASE_URL=http://${ipv4}:8787"

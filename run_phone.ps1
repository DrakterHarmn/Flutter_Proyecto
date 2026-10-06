$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $project

$adb = (Get-Command adb.exe -ErrorAction SilentlyContinue).Source
if (-not $adb) {
  $candidateAdb = Join-Path $env:LOCALAPPDATA 'Android\Sdk\platform-tools\adb.exe'
  if (Test-Path $candidateAdb) { $adb = $candidateAdb }
}

$serial = $null
if ($adb) {
  $device = & $adb devices | Where-Object { $_ -match '^\S+\s+device$' } | Select-Object -First 1
  if ($device) { $serial = ($device -split '\s+')[0] }
}
if ($serial) {
  Write-Host "Iniciando la app en el dispositivo Android $serial"
  Write-Host 'Catalogo, favoritos, solicitudes, perfil y tema usan la base privada del telefono.'
  flutter run -d $serial
} else {
  Write-Host 'No se detecto un Android por USB. Conecta el telefono y activa Depuracion USB.'
  flutter devices
  throw 'Flutter necesita el dispositivo Android conectado para iniciar la app.'
}

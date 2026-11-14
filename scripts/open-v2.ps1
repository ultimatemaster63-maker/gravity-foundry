$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
Push-Location $root
try {
    & "$PSScriptRoot/verify-v2-build.ps1"
    $place = Join-Path $root 'build/GravityFoundryV2.rbxlx'
    Write-Host "Opening verified canonical loading-line build: $place"
    Start-Process -FilePath $place -WindowStyle Hidden
} finally { Pop-Location }
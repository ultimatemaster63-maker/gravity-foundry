param([switch]$VerifyOnly)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
Push-Location $root
try {
    $relative = 'build/GravityFoundryV2.rbxlx'
    $place = Join-Path $root $relative
    # Compare Git's canonical blob representation, so CRLF conversion is harmless.
    $expected = & git rev-parse "HEAD:$relative"
    if ($LASTEXITCODE -ne 0) { throw 'Cannot find the committed canonical build.' }
    $actual = & git hash-object --path=$relative -- $relative
    if ($LASTEXITCODE -ne 0) { throw 'Cannot verify canonical build integrity.' }
    if ($actual -ne $expected) {
        Write-Warning 'Canonical build differs from the committed version. It may contain a stale Studio save or intentional uncommitted development.'
        throw 'Opening stopped. Preserve the file and review the Git diff; rebuild, verify and commit intentional changes before launching.'
    }
    & "$PSScriptRoot/verify-v2-build.ps1"
    if ($VerifyOnly) { return }
    # One reusable scratch filename, outside the repository. Never open the canonical file.
    $scratchRoot = Join-Path $env:LOCALAPPDATA 'GravityFoundry/Playtest'
    New-Item -ItemType Directory -Path $scratchRoot -Force | Out-Null
    $scratch = Join-Path $scratchRoot 'GravityFoundryV2-Playtest.rbxlx'
    $holding = Get-Process RobloxStudioBeta -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowTitle -like '*GravityFoundryV2-Playtest*' }
    if ($holding) { throw 'The playtest copy is already open. Close that Studio window before launching a fresh copy.' }
    Copy-Item -LiteralPath $place -Destination $scratch -Force
    Write-Host "Opening disposable playtest copy: $scratch"
    Write-Host 'Studio saves affect this scratch copy only. Canonical development checkpoints belong in Git.'
    Start-Process -FilePath $scratch -WindowStyle Hidden
} finally { Pop-Location }

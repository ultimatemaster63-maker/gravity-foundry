param(
    [Parameter(Mandatory=$true)][string]$Scenery,
    [string]$Output = 'build/GravityFoundryV2-Stage4-Playable.rbxlx'
)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
Push-Location $projectRoot
try {
    & "$env:USERPROFILE/.rokit/bin/rojo.exe" build v2.project.json -o build/Stage4-Code.rbxlx
    if ($LASTEXITCODE -ne 0) { throw 'Rojo build failed' }
    [xml]$scene = Get-Content -LiteralPath $Scenery -Raw
    [xml]$code = Get-Content -LiteralPath build/Stage4-Code.rbxlx -Raw
    # Replace only the three mapped code folders; preserve Studio scenery and settings.
    foreach ($mapping in @(
        @('ReplicatedStorage','GravityFoundryShared'),
        @('ServerScriptService','GravityFoundryV2Server'),
        @('StarterPlayer','GravityFoundryV2Client')
    )) {
        $service,$name = $mapping
        $source = $code.SelectSingleNode("/roblox/Item[@class='$service']//Item[Properties/string[@name='Name']='$name']")
        $existing = $scene.SelectSingleNode("/roblox/Item[@class='$service']//Item[Properties/string[@name='Name']='$name']")
        if (!$source -or !$existing) { throw "Mapped folder missing: $name" }
        $copy = $scene.ImportNode($source,$true)
        foreach ($item in @($copy) + @($copy.SelectNodes('.//Item'))) {
            $item.SetAttribute('referent', 'RBX' + [guid]::NewGuid().ToString('N'))
        }
        $null = $existing.ParentNode.ReplaceChild($copy,$existing)
    }
    $scene.Save([IO.Path]::GetFullPath($Output))
    Write-Output "Built visual V2 place: $Output"
} finally { Pop-Location }

param(
    [string]$Scenery = 'places/BreakerQuay.scene.rbxlx',
    [string]$Output = 'build/GravityFoundryV2.rbxlx'
)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
Push-Location $projectRoot
try {
    & "$env:USERPROFILE/.rokit/bin/rojo.exe" build v2.project.json -o build/V2-Code.rbxlx
    if ($LASTEXITCODE -ne 0) { throw 'Rojo build failed' }
    [xml]$scene = Get-Content -LiteralPath $Scenery -Raw
    [xml]$code = Get-Content -LiteralPath build/V2-Code.rbxlx -Raw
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
    $quay = $scene.SelectSingleNode("/roblox/Item[@class='Workspace']/Item[Properties/string[@name='Name']='BreakerQuayArtStudy']")
    $template = $scene.SelectSingleNode("/roblox/Item[@class='ReplicatedStorage']//Item[Properties/string[@name='Name']='RusthandV2']")
    $display = $scene.SelectSingleNode("/roblox/Item[@class='Workspace']/Item[Properties/string[@name='Name']='Tidemark Atlas - Experimental Display']")
    if (!$quay -or !$template -or !$display) { throw 'Canonical build is missing authored art or fitted equipment' }
    if ($template.SelectNodes(".//Item[@class='MeshPart']").Count -ne 32) { throw 'Rusthand mesh template changed unexpectedly' }
    if ($display.SelectNodes(".//Item[@class='MeshPart']").Count -ne 122) { throw 'Atlas display mesh count changed unexpectedly' }
    $scene.Save([IO.Path]::GetFullPath($Output))
    Write-Output "Built visual V2 place: $Output"
} finally { Pop-Location }

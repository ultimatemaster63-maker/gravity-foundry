param(
    [string]$Scenery = 'places/BreakerQuay.scene.rbxlx',
    [string]$Output = 'build/GravityFoundryV2.rbxlx',
    [switch]$StudioAcceptance,
    [switch]$ContractAcceptance,
    [ValidateSet('Sentry','Heavy')][string]$AcceptanceRoute = 'Sentry'
)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
Push-Location $projectRoot
try {
    & "$env:USERPROFILE/.rokit/bin/stylua.exe" --check src/v2
    if ($LASTEXITCODE -ne 0) { throw 'V2 formatting or syntax failed; playable build retained' }
    & "$env:USERPROFILE/.rokit/bin/selene.exe" src/v2
    if ($LASTEXITCODE -ne 0) { throw 'V2 lint failed; playable build retained' }
    & "$env:USERPROFILE/.rokit/bin/rojo.exe" build v2.project.json -o build/V2-Code.rbxlx
    if ($LASTEXITCODE -ne 0) { throw 'Rojo build failed' }
    [xml]$scene = Get-Content -LiteralPath $Scenery -Raw -Encoding UTF8
    # Imported PBR source maps are authoritative. Do not ship Studio's stale generated pack cache.
    foreach ($variant in @($scene.SelectNodes("//Item[@class='MaterialVariant'][starts-with(Properties/string[@name='Name'],'LF_')]"))) {
        foreach ($cache in @($variant.SelectNodes("Properties/Content[@name='TexturePackContent']"))) {
            $cache.InnerXml = '<null />'
        }
    }
    [xml]$code = Get-Content -LiteralPath build/V2-Code.rbxlx -Raw -Encoding UTF8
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
    if (!$display.SelectSingleNode("Item[Properties/string[@name='Name']='Atlas V4']") -or $display.SelectNodes(".//Item[@class='MeshPart']").Count -ne 115) { throw 'Atlas V4 display is missing or incomplete' }
    # A scenery snapshot may contain an old opt-in runner outside mapped code.
    # Shipping builds must never auto-play contracts or move the player's character.
    foreach ($runner in @($scene.SelectNodes("//Item[@class='LocalScript'][Properties/string[@name='Name']='V2Acceptance' or Properties/string[@name='Name']='V2ContractAcceptance']"))) {
        $null = $runner.ParentNode.RemoveChild($runner)
    }
    if ($StudioAcceptance -or $ContractAcceptance) {
        $client = $scene.SelectSingleNode("/roblox/Item[@class='StarterPlayer']//Item[Properties/string[@name='Name']='GravityFoundryV2Client']")
        # Both switches use the current contract flow; the older Ferrite-ammunition
        # runner is retained on disk for historical reference only.
        $testNames = @('V2ContractAcceptance')
        foreach ($test in $testNames) {
            $runner = $scene.CreateElement('Item')
            $runner.SetAttribute('class','LocalScript')
            $runner.SetAttribute('referent','RBX' + [guid]::NewGuid().ToString('N'))
            $runner.InnerXml = '<Properties><string name="Name">' + $test + '</string><ProtectedString name="Source"></ProtectedString></Properties>'
            $source = Get-Content -LiteralPath "tests/$test.client.luau" -Raw -Encoding UTF8
            if ($test -eq 'V2Acceptance' -and $AcceptanceRoute -eq 'Heavy') {
                $source = $source.Replace('--!strict', "--!strict`nscript:SetAttribute('HeavyRoute', true)")
            }
            $null = $runner.SelectSingleNode('Properties/ProtectedString').AppendChild($scene.CreateCDataSection($source))
            $null = $client.AppendChild($runner)
        }
    }
    $candidate = $Output + ".pending.rbxlx"
    $scene.Save([IO.Path]::GetFullPath($candidate))
    if (!$StudioAcceptance -and !$ContractAcceptance) { & "$PSScriptRoot/verify-v2-build.ps1" -Place $candidate }
    Move-Item -LiteralPath $candidate -Destination $Output -Force
    Write-Output "Built visual V2 place: $Output"
} finally { Pop-Location }

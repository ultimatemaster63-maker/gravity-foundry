param([string]$Place = 'build/GravityFoundryV2.rbxlx')
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
[xml]$placeXml = Get-Content -LiteralPath (Join-Path $root $Place) -Raw -Encoding UTF8
$project = Get-Content (Join-Path $root 'v2.project.json') -Raw | ConvertFrom-Json
$script:count = 0
function Verify-Tree($node, $xmlNode) {
    foreach ($prop in $node.PSObject.Properties) {
        if ($prop.Name.StartsWith('$')) { continue }
        $item = $xmlNode.SelectSingleNode("Item[Properties/string[@name='Name']='" + $prop.Name + "']")
        if (!$item) { throw ('Missing mapped instance: ' + $prop.Name) }
        $path = $prop.Value.'$path'
        if ($path) {
            $expected = [IO.File]::ReadAllText((Join-Path $root $path)).Replace("`r`n","`n")
            $actual = $item.SelectSingleNode('Properties/*[@name="Source"]').InnerText.Replace("`r`n","`n")
            if ($expected -cne $actual) { throw ('Stale packaged script: ' + $path) }
            $script:count++
        } else { Verify-Tree $prop.Value $item }
    }
}
Verify-Tree $project.tree $placeXml.DocumentElement
if ($placeXml.SelectNodes("//Item[@class='LocalScript'][Properties/string[@name='Name']='V2ContractAcceptance' or Properties/string[@name='Name']='V2Acceptance']").Count) { throw 'Acceptance runner in shipping build' }
Write-Output "Verified $script:count packaged scripts match source: $Place"

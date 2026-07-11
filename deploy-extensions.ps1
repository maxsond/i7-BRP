# deploy-extensions.ps1
# Copies extension.i7x and all chapter sub-extensions to the Inform Extensions folder.
# Called by compile.bat before every compile.

# Before this extension can go public, these extensions must be split into their own repos

$ErrorActionPreference = "Stop"

$extDir     = "C:\Users\USER01\Documents\Inform\Projects\BRP.materials\Extensions\Daniel Maxson"
$srcDir     = $PSScriptRoot
$chaptersDir = Join-Path $srcDir "chapters"

Copy-Item -Path "$srcDir\extension.i7x" -Destination "$extDir\BRP.i7x" -Force
Write-Host "Deployed: BRP.i7x"

Get-ChildItem -Path $chaptersDir -Filter "BRP Chapter *.i7x" | ForEach-Object {
    Copy-Item -Path $_.FullName -Destination "$extDir\$($_.Name)" -Force
    Write-Host "Deployed: $($_.Name)"
}

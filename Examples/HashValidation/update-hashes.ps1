# update-hashes.ps1 — Updates SHA256 hashes in plugins.json after build
# Runs from the output directory (cd /d "$(OUTPUTDIR)" && powershell ... )
#
# DEMO ONLY — The unsigned plugins.json can be tampered with freely.
# For production, sign the manifest or embed hashes in a signed executable.

$BinDir = Get-Location
$jsonPath = Join-Path $BinDir "plugins.json"
if (-not (Test-Path $jsonPath)) {
    Write-Host "ERROR: plugins.json not found in $BinDir"
    exit 1
}

$json = Get-Content $jsonPath -Raw | ConvertFrom-Json
foreach ($plugin in $json.plugins) {
    $bplPath = Join-Path $BinDir "$($plugin.file).bpl"
    if (Test-Path $bplPath) {
        $hash = (Get-FileHash $bplPath -Algorithm SHA256).Hash.ToLower()
        $plugin.sha256 = $hash
        Write-Host "  $($plugin.file): $hash"
    } else {
        Write-Host "  $($plugin.file): BPL not found, hash left empty"
        $plugin.sha256 = ""
    }
}
$json | ConvertTo-Json -Depth 10 | Set-Content $jsonPath -Encoding UTF8
Write-Host "plugins.json updated with current SHA256 hashes"

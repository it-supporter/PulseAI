Set-StrictMode -Version Latest

$ModuleRoot = $PSScriptRoot

$PrivateLoadOrder = @(
    "Private\Invoke-PulseTestCapability.ps1"
)

$PublicLoadOrder = @()

$AllFiles = @()

foreach ($relativePath in ($PrivateLoadOrder + $PublicLoadOrder)) {

    $fullPath = Join-Path $ModuleRoot $relativePath

    if (-not (Test-Path -LiteralPath $fullPath)) {
        throw "[PulseAI.Tools] Missing file → $fullPath"
    }

    $AllFiles += $fullPath
}

foreach ($file in $AllFiles) {
    . $file
}
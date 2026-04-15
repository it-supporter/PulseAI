# ============================================================
# PulseAI.Discovery.psm1
# Deterministic module discovery (Discovery Layer)
# ============================================================

Set-StrictMode -Version Latest

Write-Host ">>> LOADED MODULE: PulseAI.Discovery.psm1 (DEV VERSION)" -ForegroundColor Red

# ------------------------------------------------------------
# Resolve module root
# ------------------------------------------------------------

$ModuleRoot = $PSScriptRoot

if (-not $ModuleRoot) {
    throw "[PulseAI.Discovery] Failed to resolve module root"
}

Write-Host "[Probe] PSScriptRoot = $ModuleRoot" -ForegroundColor DarkGray

# ------------------------------------------------------------
# Define load order (EXPLICIT, DETERMINISTIC)
# ------------------------------------------------------------

$PrivateLoadOrder = @(
    # (intentionally empty — Discovery remains minimal)
)

$PublicLoadOrder = @(
    "Public\Invoke-PulseDiscovery.ps1"
)

# ------------------------------------------------------------
# Resolve file paths
# ------------------------------------------------------------

$AllFiles = @()

foreach ($relativePath in ($PrivateLoadOrder + $PublicLoadOrder)) {

    $fullPath = Join-Path $ModuleRoot $relativePath

    Write-Host "[Probe] Resolving: $relativePath" -ForegroundColor DarkGray

    if (-not (Test-Path -LiteralPath $fullPath)) {
        throw "[PulseAI.Discovery] Missing required file → $fullPath"
    }

    $AllFiles += $fullPath
}

# ------------------------------------------------------------
# Load files (deterministic)
# ------------------------------------------------------------

foreach ($file in $AllFiles) {
    Write-Host "[Probe] Loading: $file" -ForegroundColor DarkGray
    . $file
}

Write-Host "[Probe] All files loaded" -ForegroundColor Green

# ------------------------------------------------------------
# Validate required functions (STRICT)
# ------------------------------------------------------------

$RequiredFunctions = @(
    "Invoke-PulseDiscovery"
)

foreach ($fn in $RequiredFunctions) {

    $cmd = Get-Command $fn -ErrorAction SilentlyContinue

    if (-not $cmd) {
        throw "[PulseAI.Discovery] Required function not found → $fn"
    }

    Write-Host "[Probe] Verified: $fn" -ForegroundColor Green
}

# ------------------------------------------------------------
# Export public API (STRICT SURFACE)
# ------------------------------------------------------------

Export-ModuleMember -Function Invoke-PulseDiscovery

Write-Host ">>> MODULE READY: PulseAI.Discovery (DEV VERSION)" -ForegroundColor Green
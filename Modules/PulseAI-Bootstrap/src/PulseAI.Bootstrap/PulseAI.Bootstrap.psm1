# ============================================================
# PulseAI.Bootstrap — Deterministic Module Loader
# ============================================================

Set-StrictMode -Version Latest

Write-Host ">>> LOADED MODULE: PulseAI.Bootstrap.psm1 (DEV VERSION)" -ForegroundColor Red

# ------------------------------------------------------------
# Resolve root
# ------------------------------------------------------------

$root = $PSScriptRoot

Write-Host "[Probe] PSScriptRoot = $root" -ForegroundColor DarkGray

# ------------------------------------------------------------
# Define deterministic load order
# ------------------------------------------------------------

$loadOrder = @(
    # Enrollment (depends on UI)
    "Private\Enrollment\Resolve-PulseEnrollment.ps1",

    # Public API (top level)
    "Public\Invoke-PulseBootstrap.ps1"
)

# ------------------------------------------------------------
# Resolve and validate paths
# ------------------------------------------------------------

$resolvedPaths = @()

foreach ($relativePath in $loadOrder) {

    $fullPath = Join-Path $root $relativePath

    Write-Host "[Probe] Resolving: $relativePath" -ForegroundColor DarkGray

    if (-not (Test-Path -LiteralPath $fullPath)) {
        throw "[PulseAI] Missing required file → $fullPath"
    }

    $resolvedPaths += $fullPath
}

# ------------------------------------------------------------
# Load files (deterministic order)
# ------------------------------------------------------------

foreach ($file in $resolvedPaths) {

    Write-Host "[Probe] Loading: $file" -ForegroundColor Cyan

    . $file
}

Write-Host "[Probe] All files loaded" -ForegroundColor Green

# ------------------------------------------------------------
# Validate required functions exist
# ------------------------------------------------------------

$requiredFunctions = @(
    "Resolve-PulseEnrollment",
    "Invoke-PulseBootstrap"
)

foreach ($fn in $requiredFunctions) {

    if (-not (Get-Command $fn -ErrorAction SilentlyContinue)) {
        throw "[PulseAI] Required function missing after load → $fn"
    }

    Write-Host "[Probe] Verified: $fn" -ForegroundColor DarkGray
}

# ------------------------------------------------------------
# Export surface (STRICT)
# ------------------------------------------------------------

Export-ModuleMember -Function Invoke-PulseBootstrap

Write-Host "[Probe] Export completed: Invoke-PulseBootstrap" -ForegroundColor Green

# ------------------------------------------------------------
# Final visibility check
# ------------------------------------------------------------

$visible = Get-Command Invoke-PulseBootstrap -ErrorAction SilentlyContinue

Write-Host "[Probe] Final command visibility: $($null -ne $visible)" -ForegroundColor DarkGray

Write-Host ">>> MODULE READY: PulseAI.Bootstrap (DEV VERSION)" -ForegroundColor Red
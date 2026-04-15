# ============================================================
# PulseAI.Runtime.psm1
# ============================================================

Set-StrictMode -Version Latest

Write-Host ">>> LOADED MODULE: PulseAI.Runtime.psm1 (DEV VERSION)" -ForegroundColor Red

$ModuleRoot = $PSScriptRoot

if (-not $ModuleRoot) {
    throw "[PulseAI.Runtime] Failed to resolve module root"
}

Write-Host "[Probe] PSScriptRoot = $ModuleRoot" -ForegroundColor DarkGray

# ------------------------------------------------------------
# Load order (STRICT + MINIMAL)
# ------------------------------------------------------------

$LoadOrder = @(
    # Capability system (order matters!)
    "Private\Capability\New-PulseCapabilityRegistry.ps1"
    "Private\Capability\New-PulseCapabilityDefinition.ps1"
    "Private\Capability\Register-PulseCapability.ps1"
    "Private\Capability\Resolve-PulseModuleCapabilities.ps1"
    "Private\Capability\Register-PulseModuleCapabilities.ps1"
    "Private\Capability\Invoke-PulseCapability.ps1"

    # Public API
    "Public\Start-PulseRuntime.ps1"
    "Public\Invoke-PulseCapability.ps1"
)

# ------------------------------------------------------------
# Load files (DETERMINISTIC)
# ------------------------------------------------------------

foreach ($relativePath in $LoadOrder) {

    $fullPath = Join-Path $ModuleRoot $relativePath

    Write-Host "[Probe] Loading: $relativePath" -ForegroundColor DarkGray

    if (-not (Test-Path -LiteralPath $fullPath)) {
        throw "[PulseAI.Runtime] Missing required file → $fullPath"
    }

    . $fullPath
}

Write-Host "[Probe] All files loaded" -ForegroundColor Green

# ------------------------------------------------------------
# Validate required functions (CRITICAL)
# ------------------------------------------------------------

$RequiredFunctions = @(
    "Start-PulseRuntime"
    "New-PulseCapabilityRegistry"
    "Resolve-PulseModuleCapabilities"
    "Register-PulseModuleCapabilities"
)

foreach ($fn in $RequiredFunctions) {

    if (-not (Get-Command $fn -ErrorAction SilentlyContinue)) {
        throw "[PulseAI.Runtime] Required function missing → $fn"
    }

    Write-Host "[Probe] Verified: $fn" -ForegroundColor Green
}

# ------------------------------------------------------------
# Export public API
# ------------------------------------------------------------

Export-ModuleMember -Function Start-PulseRuntime, Invoke-PulseCapability

Write-Host ">>> MODULE READY: PulseAI.Runtime (DEV VERSION)" -ForegroundColor Green
# ============================================================
# Start-PulseRuntime.ps1
# Clean Runtime Orchestrator (Deterministic)
# ============================================================

function Start-PulseRuntime {

    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [pscustomobject]$SystemModel
    )

    $ErrorActionPreference = "Stop"

    Write-Host "[Runtime] START" -ForegroundColor Cyan

    # ------------------------------------------------------------
    # Validate SystemModel
    # ------------------------------------------------------------

    if (-not $SystemModel.Modules) {
        throw "[Runtime] Missing Modules"
    }

    # ------------------------------------------------------------
    # Import ONLY feature modules (CRITICAL)
    # ------------------------------------------------------------

    $runtimeModules = @()

    foreach ($module in $SystemModel.Modules) {

        # Skip control-plane modules
        if ($module.Name -in @(
            "PulseAI-Bootstrap",
            "PulseAI-Discovery",
            "PulseAI-Runtime"
        )) {
            continue
        }

        Write-Host "[Runtime] Importing: $($module.Name)" -ForegroundColor Cyan

        Microsoft.PowerShell.Core\Import-Module `
            -Name $module.ModuleFile `
            -Force `
            -ErrorAction Stop

        $runtimeModules += $module
    }

    # ------------------------------------------------------------
    # Capability system (DTO-driven)
    # ------------------------------------------------------------

    Write-Host "[Runtime] Initializing Capability System" -ForegroundColor Cyan

    $registry = New-PulseCapabilityRegistry

    $capabilities = Resolve-PulseModuleCapabilities -Modules $runtimeModules

    if ($capabilities) {
        Register-PulseModuleCapabilities `
            -Registry $registry `
            -Capabilities $capabilities
    }

    # ------------------------------------------------------------
    # Final DTO
    # ------------------------------------------------------------

    $final = [pscustomobject]@{
        Identity     = $SystemModel.Identity
        Environment  = $SystemModel.Environment
        Modules      = $runtimeModules
        Capabilities = $registry
    }

    Write-Host "[Runtime] COMPLETE" -ForegroundColor Green

    return ,$final
}
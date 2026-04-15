# ============================================================
# Invoke-PulseBootstrap.ps1
# Clean Composition Root (Bootstrap)
# ============================================================

function Invoke-PulseBootstrap {

    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$SystemRoot
    )

    $ErrorActionPreference = "Stop"

    # ------------------------------------------------------------
    # Validate entry (BOUNDARY)
    # ------------------------------------------------------------

    if (-not (Test-Path -LiteralPath $SystemRoot)) {
        throw "[PulseAI] SystemRoot path does not exist → $SystemRoot"
    }

    # ------------------------------------------------------------
    # Resolve Enrollment (BOUNDARY)
    # ------------------------------------------------------------

    $enrollment = Resolve-PulseEnrollment -SystemRoot $SystemRoot

    if (-not $enrollment -or -not $enrollment.ModuleRoot) {
        throw "[PulseAI] Enrollment failed or incomplete"
    }

    # ------------------------------------------------------------
    # Build Bootstrap Context (TRUSTED DTO)
    # ------------------------------------------------------------

    $bootstrapData = [pscustomobject]@{
        Name         = $enrollment.Name
        Icon         = $enrollment.Icon
        ComputerName = $enrollment.ComputerName

        SystemRoot   = $SystemRoot
        ModuleRoot   = $enrollment.ModuleRoot
    }

    # ------------------------------------------------------------
    # Import Discovery (DETERMINISTIC)
    # ------------------------------------------------------------

    $discoveryModulePath = Join-Path `
        $bootstrapData.ModuleRoot `
        "PulseAI-Discovery\src\PulseAI.Discovery\PulseAI.Discovery.psd1"

    if (-not (Test-Path -LiteralPath $discoveryModulePath)) {
        throw "[PulseAI] Discovery module not found → $discoveryModulePath"
    }

    Microsoft.PowerShell.Core\Import-Module `
        -Name $discoveryModulePath `
        -Force `
        -ErrorAction Stop

    if (-not (Get-Command Invoke-PulseDiscovery -ErrorAction SilentlyContinue)) {
        throw "[PulseAI] Invoke-PulseDiscovery not available"
    }

    # ------------------------------------------------------------
    # Execute Discovery
    # ------------------------------------------------------------

    $systemModel = Invoke-PulseDiscovery -BootstrapData $bootstrapData

    if (-not $systemModel) {
        throw "[PulseAI] Discovery returned null"
    }

    # ------------------------------------------------------------
    # Import Runtime (DETERMINISTIC)
    # ------------------------------------------------------------

    $runtimeModulePath = Join-Path `
        $bootstrapData.ModuleRoot `
        "PulseAI-Runtime\src\PulseAI.Runtime\PulseAI.Runtime.psd1"

    if (-not (Test-Path -LiteralPath $runtimeModulePath)) {
        return $systemModel
    }

    Microsoft.PowerShell.Core\Import-Module `
        -Name $runtimeModulePath `
        -Force `
        -ErrorAction Stop

    if (-not (Get-Command Start-PulseRuntime -ErrorAction SilentlyContinue)) {
        throw "[PulseAI] Start-PulseRuntime not available"
    }

    # ------------------------------------------------------------
    # Execute Runtime (DIRECT INVOCATION — FIXED)
    # ------------------------------------------------------------

    $runtimeResult = Start-PulseRuntime -SystemModel $systemModel

    if (-not $runtimeResult) {
        throw "[PulseAI] Runtime returned null"
    }

    return $runtimeResult
}
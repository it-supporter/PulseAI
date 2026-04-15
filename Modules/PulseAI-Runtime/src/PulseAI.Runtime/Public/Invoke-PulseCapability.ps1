# ============================================================
# Invoke-PulseCapability.ps1
# Public Runtime Entry (PCS Invocation Boundary)
# ============================================================

function Invoke-PulseCapability {

    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [pscustomobject]$Context,

        [Parameter(Mandatory)]
        [pscustomobject]$Registry,

        [Parameter(Mandatory)]
        [string]$Id,

        [Parameter()]
        [hashtable]$InputObject
    )

    $ErrorActionPreference = "Stop"

    # ------------------------------------------------------------
    # Validate input
    # ------------------------------------------------------------

    if (-not $Context) {
        throw "[Invoke] Context is required"
    }

    if (-not $Registry) {
        throw "[Invoke] Registry is required"
    }

    if ([string]::IsNullOrWhiteSpace($Id)) {
        throw "[Invoke] Capability Id is required"
    }

    if ($null -eq $InputObject) {
        $InputObject = @{}
    }

    if ($InputObject -isnot [hashtable]) {
        throw "[Invoke] InputObject must be hashtable"
    }

    # ------------------------------------------------------------
    # Resolve descriptor
    # ------------------------------------------------------------

    if (-not $Registry.Capabilities.ContainsKey($Id)) {
        throw "[Invoke] Capability not found → $Id"
    }

    $descriptor = $Registry.Capabilities[$Id]

    if (-not $descriptor.Handler) {
        throw "[Invoke] Handler missing → $Id"
    }

    $handlerName = $descriptor.Handler

    # ------------------------------------------------------------
    # Resolve handler (late binding)
    # ------------------------------------------------------------

    $cmd = Get-Command -Name $handlerName -CommandType Function -ErrorAction SilentlyContinue

    if (-not $cmd) {
        throw "[Invoke] Handler not found → $handlerName"
    }

    # ------------------------------------------------------------
    # Execute
    # ------------------------------------------------------------

    try {
        return & $cmd `
            -Context $Context `
            -InputObject $InputObject
    }
    catch {
        $msg = $_.Exception.Message
        if (-not $msg) { $msg = "Unknown error" }

        throw "[Invoke] Execution failed → $Id → $msg"
    }
}
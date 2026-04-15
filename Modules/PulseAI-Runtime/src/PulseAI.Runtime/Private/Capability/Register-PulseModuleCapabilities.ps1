function Register-PulseModuleCapabilities {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [hashtable] $Registry,

        [Parameter()]
        [array] $Capabilities
    )

    Set-StrictMode -Version Latest

    # ------------------------------------------------------------
    # Guard: Nothing to register
    # ------------------------------------------------------------

    if (-not $Capabilities -or $Capabilities.Count -eq 0) {
        return
    }

    # ------------------------------------------------------------
    # Register capabilities
    # ------------------------------------------------------------

    foreach ($cap in $Capabilities) {
        Register-PulseCapability `
            -Registry $Registry `
            -Capability $cap
    }
}
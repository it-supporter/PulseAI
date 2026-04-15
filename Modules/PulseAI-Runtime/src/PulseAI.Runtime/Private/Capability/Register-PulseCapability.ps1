function Register-PulseCapability {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [hashtable] $Registry,

        [Parameter(Mandatory)]
        [psobject] $Capability
    )

    Set-StrictMode -Version Latest

    # ------------------------------------------------------------
    # Guard: Registry validation
    # ------------------------------------------------------------
    if ($null -eq $Registry) {
        throw "Register-PulseCapability: Registry cannot be null"
    }

    if (-not $Registry.ContainsKey("Capabilities")) {
        throw "Register-PulseCapability: Registry missing 'Capabilities' container"
    }

    if ($Registry.Capabilities -isnot [hashtable]) {
        throw "Register-PulseCapability: Registry.Capabilities must be a hashtable"
    }

    # ------------------------------------------------------------
    # Guard: Capability validation
    # ------------------------------------------------------------
    if ($null -eq $Capability) {
        throw "Register-PulseCapability: Capability cannot be null"
    }

    if (-not $Capability.PSObject.Properties["Id"]) {
        throw "Register-PulseCapability: Capability missing 'Id'"
    }

    $id = [string] $Capability.Id

    if ([string]::IsNullOrWhiteSpace($id)) {
        throw "Register-PulseCapability: Capability Id cannot be empty"
    }

    # ------------------------------------------------------------
    # Guard: Duplicate prevention
    # ------------------------------------------------------------
    if ($Registry.Capabilities.ContainsKey($id)) {
        throw "Register-PulseCapability: Duplicate capability '$id'"
    }

    # ------------------------------------------------------------
    # Register (PURE MUTATION)
    # ------------------------------------------------------------
    $Registry.Capabilities[$id] = $Capability

    # ------------------------------------------------------------
    # No return (mutation only)
    # ------------------------------------------------------------
}
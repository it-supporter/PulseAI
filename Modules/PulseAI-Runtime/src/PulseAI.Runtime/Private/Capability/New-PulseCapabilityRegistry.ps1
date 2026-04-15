function New-PulseCapabilityRegistry {
    [CmdletBinding()]
    param()

    Set-StrictMode -Version Latest

    return @{
        Capabilities = @{}
    }
}
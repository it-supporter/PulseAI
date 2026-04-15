function Invoke-PulseCapability {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [hashtable] $Context,

        [Parameter(Mandatory)]
        [hashtable] $Registry,

        [Parameter(Mandatory)]
        [string] $Id,

        [Parameter()]
        [hashtable] $InputObject
    )

    Set-StrictMode -Version Latest

    # ------------------------------------------------------------
    # Guard: Context
    # ------------------------------------------------------------
    if ($null -eq $Context) {
        throw "Invoke-PulseCapability: Context cannot be null"
    }

    if (-not $Context.ContainsKey("Environment")) {
        throw "Invoke-PulseCapability: Context missing Environment"
    }

    # ------------------------------------------------------------
    # Guard: Registry
    # ------------------------------------------------------------
    if ($null -eq $Registry) {
        throw "Invoke-PulseCapability: Registry cannot be null"
    }

    if (-not $Registry.ContainsKey("Capabilities")) {
        throw "Invoke-PulseCapability: Registry missing Capabilities"
    }

    # ------------------------------------------------------------
    # Guard: Id
    # ------------------------------------------------------------
    if ([string]::IsNullOrWhiteSpace($Id)) {
        throw "Invoke-PulseCapability: Id cannot be empty"
    }

    # ------------------------------------------------------------
    # Normalize Input
    # ------------------------------------------------------------
    if ($null -eq $InputObject) {
        $InputObject = @{}
    }

    if ($InputObject -isnot [hashtable]) {
        throw "Invoke-PulseCapability: InputObject must be hashtable"
    }

    # ------------------------------------------------------------
    # Resolve capability
    # ------------------------------------------------------------
    if (-not $Registry.Capabilities.ContainsKey($Id)) {
        throw "Invoke-PulseCapability: Capability not found '$Id'"
    }

    $cap = $Registry.Capabilities[$Id]

    # ------------------------------------------------------------
    # Validate capability structure (minimal, already validated earlier)
    # ------------------------------------------------------------
    if (-not $cap.PSObject.Properties["Handler"]) {
        throw "Invoke-PulseCapability: Capability missing Handler → $Id"
    }

    $handler = $cap.Handler

    # ------------------------------------------------------------
    # Resolve handler
    # ------------------------------------------------------------
    $resolvedHandler = $null

    if ($handler -is [string]) {

        $cmd = Get-Command -Name $handler -ErrorAction SilentlyContinue

        if ($null -eq $cmd) {
            throw "Invoke-PulseCapability: Handler not found '$handler'"
        }

        $resolvedHandler = $cmd
    }
    elseif ($handler -is [scriptblock]) {

        $resolvedHandler = $handler
    }
    else {
        throw "Invoke-PulseCapability: Invalid handler type for '$Id'"
    }

    # ------------------------------------------------------------
    # Build ExecutionContext (MANDATORY STRUCTURE)
    # ------------------------------------------------------------
    $executionContext = @{
        System = $Context
        Input  = $InputObject
        Meta   = @{
            CapabilityId = $Id
            Timestamp    = (Get-Date).ToString("o")
            Mode         = $Context.Environment.Mode
        }
    }

    # ------------------------------------------------------------
    # Execute
    # ------------------------------------------------------------
    $result = $null

    try {

        if ($handler -is [string]) {

            $result = & $resolvedHandler `
                -Context $executionContext `
                -InputObject $InputObject
        }
        else {

            $result = & $resolvedHandler `
                $executionContext
        }
    }
    catch {
        $msg = $_.Exception.Message
        if (-not $msg) { $msg = "Unknown error" }

        throw "Invoke-PulseCapability: Execution failed → $Id → $msg"
    }

    # ------------------------------------------------------------
    # Normalize output (NO PIPELINE LEAKS)
    # ------------------------------------------------------------
    if ($null -eq $result) {
        $result = @{}
    }

    if ($result -isnot [hashtable] -and $result -isnot [pscustomobject]) {
        $result = @{
            Value = $result
        }
    }

    # ------------------------------------------------------------
    # Return (single object guarantee)
    # ------------------------------------------------------------
    return ,$result
}
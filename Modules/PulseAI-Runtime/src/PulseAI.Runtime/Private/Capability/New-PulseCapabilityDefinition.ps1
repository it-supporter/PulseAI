function New-PulseCapabilityDefinition {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [hashtable] $Definition,

        [Parameter(Mandatory)]
        [string] $ModuleName
    )

    Set-StrictMode -Version Latest

    # ------------------------------------------------------------
    # Guard: Definition must exist
    # ------------------------------------------------------------
    if ($null -eq $Definition) {
        throw "New-PulseCapabilityDefinition: Definition cannot be null"
    }

    # ------------------------------------------------------------
    # Required fields
    # ------------------------------------------------------------
    $requiredFields = @(
        "Namespace",
        "Name",
        "Version",
        "Type",
        "Handler"
    )

    foreach ($field in $requiredFields) {
        if (-not $Definition.ContainsKey($field) -or [string]::IsNullOrWhiteSpace($Definition[$field])) {
            throw "New-PulseCapabilityDefinition: Missing required field '$field'"
        }
    }

    # ------------------------------------------------------------
    # Normalize fields
    # ------------------------------------------------------------
    $namespace  = [string] $Definition.Namespace
    $name       = [string] $Definition.Name
    $version    = [string] $Definition.Version
    $type       = [string] $Definition.Type
    $handler    = $Definition.Handler

    # Optional
    $inputType  = if ($Definition.ContainsKey("InputType"))  { [string] $Definition.InputType }  else { "None" }
    $outputType = if ($Definition.ContainsKey("OutputType")) { [string] $Definition.OutputType } else { "None" }

    # ------------------------------------------------------------
    # Validate type
    # ------------------------------------------------------------
    $allowedTypes = @("Query", "Command", "System")

    if ($allowedTypes -notcontains $type) {
        throw "New-PulseCapabilityDefinition: Invalid Type '$type' (Allowed: Query, Command, System)"
    }

    # ------------------------------------------------------------
    # Validate handler (string or scriptblock)
    # ------------------------------------------------------------
    if ($handler -isnot [string] -and $handler -isnot [scriptblock]) {
        throw "New-PulseCapabilityDefinition: Handler must be string or scriptblock"
    }

    if ($handler -is [string] -and [string]::IsNullOrWhiteSpace($handler)) {
        throw "New-PulseCapabilityDefinition: Handler string cannot be empty"
    }

    # ------------------------------------------------------------
    # Build Id (CANONICAL)
    # ------------------------------------------------------------
    $id = "{0}.{1}.v{2}" -f $namespace, $name, $version

    # ------------------------------------------------------------
    # Construct DTO (STRICT)
    # ------------------------------------------------------------
    $capability = [PSCustomObject]@{
        Id         = $id
        Namespace  = $namespace
        Name       = $name
        Version    = $version
        Type       = $type

        InputType  = $inputType
        OutputType = $outputType

        Handler    = $handler
        Module     = $ModuleName
    }

    # ------------------------------------------------------------
    # Return (single object guarantee)
    # ------------------------------------------------------------
    return ,$capability
}
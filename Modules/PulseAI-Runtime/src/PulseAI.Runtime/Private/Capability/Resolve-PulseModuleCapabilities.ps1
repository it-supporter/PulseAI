function Resolve-PulseModuleCapabilities {

    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [array] $Modules
    )

    Set-StrictMode -Version Latest

    $results = @()

    foreach ($module in $Modules) {

        # ------------------------------------------------------------
        # Validate module (DTO-based)
        # ------------------------------------------------------------

        if (-not $module.Name) {
            throw "[PCS] Module missing Name"
        }

        if (-not $module.ModuleFile) {
            throw "[PCS] Module missing ModuleFile → $($module.Name)"
        }

        # ------------------------------------------------------------
        # Resolve module directory (DETERMINISTIC)
        # ------------------------------------------------------------

        $moduleDir = Split-Path -Path $module.ModuleFile -Parent

        # ------------------------------------------------------------
        # Build capability manifest path
        # ------------------------------------------------------------

        $capabilityManifestPath = Join-Path `
            $moduleDir `
            "Capabilities\capabilities.psd1"

        Write-Host "[PCS] Checking: $($module.Name)" -ForegroundColor Yellow
        Write-Host "[PCS] Path: $capabilityManifestPath" -ForegroundColor DarkGray

        if (-not (Test-Path -LiteralPath $capabilityManifestPath)) {
            Write-Host "[PCS] No capability file" -ForegroundColor DarkGray
            continue
        }

        # ------------------------------------------------------------
        # Load manifest
        # ------------------------------------------------------------

        try {
            $manifest = Import-PowerShellDataFile -LiteralPath $capabilityManifestPath
        }
        catch {
            throw "[PCS] Failed to load capability manifest → $capabilityManifestPath → $($_.Exception.Message)"
        }

        if (-not $manifest.Capabilities) {
            Write-Host "[PCS] No capabilities defined" -ForegroundColor DarkGray
            continue
        }

        $rawCaps = @($manifest.Capabilities)

        Write-Host "[PCS] Found $($rawCaps.Count) capabilities" -ForegroundColor Cyan

        # ------------------------------------------------------------
        # Normalize capabilities
        # ------------------------------------------------------------

        foreach ($raw in $rawCaps) {

            $cap = New-PulseCapabilityDefinition `
                -Definition $raw `
                -ModuleName $module.Name

            if ($null -eq $cap) {
                throw "[PCS] Capability normalization failed → $($module.Name)"
            }

            $results += $cap
        }
    }

    return ,$results
}
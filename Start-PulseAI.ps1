# ============================================================
# Start-PulseAI.ps1
# System Entry Point (STRICT DTO BOUNDARY)
# ============================================================

param(
    [switch]$ProfileMode
)

# ------------------------------------------------------------
# PROFILE MODE (lightweight, no runtime boot)
# ------------------------------------------------------------

if ($ProfileMode) {

    $SystemRoot     = Split-Path -Parent $PSCommandPath
    $PulseEntryPath = $PSCommandPath
    $configPath     = Join-Path $SystemRoot ".pulseai\Config\profile.json"

    if (-not (Test-Path -LiteralPath $configPath)) {
        return
    }

    try {
        $config = Get-Content -LiteralPath $configPath -Raw | ConvertFrom-Json
    }
    catch {
        return
    }

    # ------------------------------------------------------------
    # Alias
    # ------------------------------------------------------------

    if ($config.AliasEnabled) {

        function Invoke-PulseAI {
            param(
                [Parameter(ValueFromRemainingArguments = $true)]
                $Arguments
            )
            & $PulseEntryPath @Arguments
        }

        Set-Alias -Name pai -Value Invoke-PulseAI -Scope Global
    }

    # ------------------------------------------------------------
    # Autostart
    # ------------------------------------------------------------

    if ($config.AutoStart) {
        & $PulseEntryPath
    }

    return
}

Write-Host ">>> LOADED FILE: Start-PulseAI.ps1 (DEV VERSION)" -ForegroundColor Red

function Start-PulseAI {

    [CmdletBinding()]
    param()

    $ErrorActionPreference = "Stop"

    Write-Host ">>> RUNNING Start-PulseAI FUNCTION (DEV VERSION)" -ForegroundColor Red
    Write-Host "[Probe] Start-PulseAI START" -ForegroundColor Cyan

    # ------------------------------------------------------------
    # Resolve SystemRoot (system root)
    # ------------------------------------------------------------

    $SystemRoot = Split-Path -Parent $PSCommandPath

    $ModulesPath = Join-Path $SystemRoot "Modules"
    $BootstrapModulePath = Join-Path $ModulesPath "PulseAI-Bootstrap\src\PulseAI.Bootstrap\PulseAI.Bootstrap.psm1"

    Write-Host "[Probe] SystemRoot       = $SystemRoot" -ForegroundColor DarkGray
    Write-Host "[Probe] BootstrapModule = $BootstrapModulePath" -ForegroundColor DarkGray

    # ------------------------------------------------------------
    # Validate paths (STRICT)
    # ------------------------------------------------------------

    if (-not (Test-Path -LiteralPath $ModulesPath)) {
        throw "[PulseAI] Modules folder not found → $ModulesPath"
    }

    if (-not (Test-Path -LiteralPath $BootstrapModulePath)) {
        throw "[PulseAI] Bootstrap module not found → $BootstrapModulePath"
    }

    # ------------------------------------------------------------
    # Import Bootstrap module
    # ------------------------------------------------------------

    Write-Host "[Probe] Importing Bootstrap module..." -ForegroundColor Cyan

    Microsoft.PowerShell.Core\Import-Module -Name $BootstrapModulePath -Force -ErrorAction Stop

    Write-Host "[Probe] Module import completed" -ForegroundColor Green

    # ------------------------------------------------------------
    # Validate export
    # ------------------------------------------------------------

    Write-Host "[Probe] Checking Invoke-PulseBootstrap..." -ForegroundColor Cyan

    $bootstrapCommand = Get-Command Invoke-PulseBootstrap -ErrorAction SilentlyContinue

    if (-not $bootstrapCommand) {

        $loadedModules = Get-Module | Select-Object Name, Path | Out-String

        throw @"
[PulseAI] Invoke-PulseBootstrap not exported from module

Module attempted:
$BootstrapModulePath

Currently loaded modules:
$loadedModules
"@
    }

    Write-Host "[Probe] Invoke-PulseBootstrap found" -ForegroundColor Green

    # ------------------------------------------------------------
    # Execute Bootstrap
    # ------------------------------------------------------------

    Write-Host "[Probe] Executing Invoke-PulseBootstrap..." -ForegroundColor Cyan

    $result = Invoke-PulseBootstrap -SystemRoot $SystemRoot

    if (-not $result) {
        throw "[PulseAI] Bootstrap returned null result"
    }

    # ------------------------------------------------------------
    # STRICT DTO VALIDATION (SYSTEM BOUNDARY)
    # ------------------------------------------------------------

    Write-Host "[Probe] Validating final system model..." -ForegroundColor Cyan

    if (-not ($result -is [pscustomobject])) {
        throw "[PulseAI] Invalid result type (expected PSCustomObject)"
    }

    $requiredFields = @(
        "Identity",
        "Environment",
        "Modules"
    )

    foreach ($field in $requiredFields) {

        if (-not ($result.PSObject.Properties.Name -contains $field)) {
            throw "[PulseAI] Missing required field → $field"
        }

        if (-not $result.$field) {
            throw "[PulseAI] Field is null → $field"
        }
    }

    # ------------------------------------------------------------
    # Validate Modules structure (DTO contract)
    # ------------------------------------------------------------

    if (-not ($result.Modules -is [array])) {
        throw "[PulseAI] Modules must be an array"
    }

    if ($result.Modules.Count -eq 0) {
        throw "[PulseAI] Modules array is empty"
    }

    foreach ($module in $result.Modules) {

        if (-not $module.Name) {
            throw "[PulseAI] Module missing Name"
        }

        if (-not $module.ModuleFile) {
            throw "[PulseAI] Module missing ModuleFile → $($module.Name)"
        }
    }

    Write-Host "[Probe] Final system model validated" -ForegroundColor Green
    Write-Host "[Probe] Start-PulseAI END" -ForegroundColor Cyan

    return $result
}

# ------------------------------------------------------------
# Execute entry
# ------------------------------------------------------------

Start-PulseAI
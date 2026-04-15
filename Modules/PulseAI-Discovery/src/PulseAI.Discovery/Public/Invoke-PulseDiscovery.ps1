function Invoke-PulseDiscovery {

    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [pscustomobject]$BootstrapData
    )

    $ErrorActionPreference = "Stop"

    Write-Host "[Discovery] START" -ForegroundColor Cyan

    # ------------------------------------------------------------
    # Validate minimal contract
    # ------------------------------------------------------------

    if (-not $BootstrapData.ModuleRoot) {
        throw "[Discovery] BootstrapData missing ModuleRoot"
    }

    $moduleRoot = $BootstrapData.ModuleRoot

    if (-not (Test-Path -LiteralPath $moduleRoot)) {
        throw "[Discovery] ModuleRoot does not exist → $moduleRoot"
    }

    Write-Host "[Discovery] Scanning modules..." -ForegroundColor DarkGray

    # ------------------------------------------------------------
    # Discover modules
    # ------------------------------------------------------------

    $moduleDirs = Get-ChildItem -Path $moduleRoot -Directory |
        Where-Object { $_.Name -like "PulseAI-*" } |
        Sort-Object Name

    if (-not $moduleDirs -or $moduleDirs.Count -eq 0) {
        throw "[Discovery] No modules found"
    }

    $modules = @()

    foreach ($dir in $moduleDirs) {

        $moduleName = $dir.Name

        Write-Host "[Discovery] Found: $moduleName" -ForegroundColor DarkGray

        $psd1Path = Join-Path $dir.FullName "src\$($moduleName.Replace('-', '.'))\$($moduleName.Replace('-', '.')).psd1"

        if (-not (Test-Path -LiteralPath $psd1Path)) {
            $psd1Path = Get-ChildItem -Path $dir.FullName -Recurse -Filter *.psd1 |
                Select-Object -First 1 -ExpandProperty FullName
        }

        if (-not $psd1Path) {
            throw "[Discovery] No module manifest found → $moduleName"
        }

        $modules += [pscustomobject]@{
            Name       = $moduleName
            ModuleFile = $psd1Path
        }
    }

    Write-Host "[Discovery] Modules discovered: $($modules.Count)" -ForegroundColor Green

    # ------------------------------------------------------------
    # Build System Model
    # ------------------------------------------------------------

    $systemModel = [pscustomobject]@{
        Identity    = [pscustomobject]@{
            Name         = $BootstrapData.Name
            ComputerName = $BootstrapData.ComputerName
            Icon         = $BootstrapData.Icon
        }

        Environment = [pscustomobject]@{
            SystemRoot = $BootstrapData.SystemRoot
            ModuleRoot = $BootstrapData.ModuleRoot
        }

        Modules = $modules
    }

    return ,$systemModel
}
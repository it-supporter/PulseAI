function Resolve-PulseEnrollment {

    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$SystemRoot
    )

    $ErrorActionPreference = "Stop"

    Write-Host "[Probe] Resolve-PulseEnrollment START" -ForegroundColor Cyan

    $computerName = $env:COMPUTERNAME

    # ------------------------------------------------------------
    # Paths
    # ------------------------------------------------------------

    if (-not (Test-Path -LiteralPath $SystemRoot)) {
        throw "[PulseAI] SystemRoot path does not exist → $SystemRoot"
    }

    $configDir  = Join-Path $SystemRoot ".pulseai\Config"
    $configFile = Join-Path $configDir "enrollment.json"

    Write-Host "[Probe] ConfigFile = $configFile" -ForegroundColor DarkGray

    # ------------------------------------------------------------
    # Existing enrollment
    # ------------------------------------------------------------

    if (Test-Path -LiteralPath $configFile) {

        Write-Host "[Probe] Existing enrollment found" -ForegroundColor Yellow

        try {
            $raw = Get-Content -LiteralPath $configFile -Raw

            if ([string]::IsNullOrWhiteSpace($raw)) {
                throw "Empty config"
            }

            $data = $raw | ConvertFrom-Json

            if (
                -not $data.ModuleRoot -or
                -not $data.Name -or
                -not $data.Icon
            ) {
                throw "Invalid config structure"
            }

            if (-not (Test-Path -LiteralPath $data.ModuleRoot)) {
                throw "ModuleRoot path invalid"
            }

            Write-Host "[Probe] Enrollment valid" -ForegroundColor Green

            return [pscustomobject]@{
                ComputerName = $computerName
                Name         = [string]$data.Name
                Icon         = [string]$data.Icon
                ModuleRoot   = [string]$data.ModuleRoot
                IsEnrolled   = $true
            }
        }
        catch {
            Write-Host "[PulseAI] Invalid enrollment config → resetting" -ForegroundColor Yellow
            Remove-Item -LiteralPath $configFile -Force -ErrorAction SilentlyContinue
        }
    }

    # ------------------------------------------------------------
    # Defaults
    # ------------------------------------------------------------

    $defaultModuleRoot = Join-Path $SystemRoot "Modules"

    Write-Host "[Probe] Default ModuleRoot = $defaultModuleRoot" -ForegroundColor DarkGray

    # ------------------------------------------------------------
    # Interactive check
    # ------------------------------------------------------------

    $isInteractive =
        (-not $env:CI) -and
        ($Host.UI -and $Host.UI.RawUI)

    # ------------------------------------------------------------
    # UI HEADER
    # ------------------------------------------------------------

    Write-Host ""
    Write-Host "========================================" -ForegroundColor DarkGray
    Write-Host "        PulseAI Enrollment              " -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor DarkGray
    Write-Host ""

    Write-Host "Machine detected: " -NoNewline
    Write-Host $computerName -ForegroundColor Green
    Write-Host ""

    try {

        # ------------------------------------------------------------
        # Machine Name
        # ------------------------------------------------------------

        if (-not $isInteractive) {
            $name = $computerName
        }
        else {
            $input = Read-Host "Machine name [$computerName]"
            if ([string]::IsNullOrWhiteSpace($input)) {
                $name = $computerName
            }
            else {
                $name = $input.Trim()
            }
        }

        $name = ($name -split '\s+')[0]

        # ------------------------------------------------------------
        # ModuleRoot
        # ------------------------------------------------------------

        if (-not $isInteractive) {
            $moduleRoot = $defaultModuleRoot
        }
        else {
            $input = Read-Host "ModuleRoot [$defaultModuleRoot]"
            if ([string]::IsNullOrWhiteSpace($input)) {
                $moduleRoot = $defaultModuleRoot
            }
            else {
                $moduleRoot = $input.Trim()
            }
        }

        if (-not (Test-Path -LiteralPath $moduleRoot)) {
            Write-Host ""
            Write-Host "Path does not exist. Creating..." -ForegroundColor Yellow
            New-Item -ItemType Directory -Path $moduleRoot -Force | Out-Null
        }

        # ------------------------------------------------------------
        # Icon selection (FIXED MENU LOOP)
        # ------------------------------------------------------------

        $options = @(
            "🏠 Home",
            "🏢 Work",
            "🏫 School",
            "💻 Laptop",
            "🖥️ Desktop",
            "🗄️ Server",
            "⚙️ Dev",
            "🔬 Lab",
            "🧠 Brain",
            "Custom emoji"
        )

        if (-not $isInteractive) {
            $selection = 0
        }
        else {

            $index = 0
            $selectionMade = $false

            try { [Console]::CursorVisible = $false } catch {}

            try {
                while (-not $selectionMade) {

                    Write-Host ""
                    Write-Host "Select machine icon:" -ForegroundColor Cyan

                    for ($i = 0; $i -lt $options.Count; $i++) {
                        if ($i -eq $index) {
                            Write-Host (" ❯ " + $options[$i]) -ForegroundColor Green
                        }
                        else {
                            Write-Host ("   " + $options[$i])
                        }
                    }

                    $key = [Console]::ReadKey($true)

                    switch ($key.Key) {
                        'UpArrow' {
                            if ($index -gt 0) { $index-- }
                        }
                        'DownArrow' {
                            if ($index -lt ($options.Count - 1)) { $index++ }
                        }
                        'Enter' {
                            $selectionMade = $true
                        }
                        'Escape' {
                            $selectionMade = $true
                            $index = 0
                        }
                    }

                    if (-not $selectionMade) {
                        $targetTop = [Math]::Max(0, [Console]::CursorTop - ($options.Count + 2))
                        try { [Console]::SetCursorPosition(0, $targetTop) } catch {}
                    }
                }
            }
            finally {
                try { [Console]::CursorVisible = $true } catch {}
            }

            $selection = $index
        }

        # ------------------------------------------------------------
        # Resolve icon
        # ------------------------------------------------------------

        $icon = "💻"

        switch ($selection) {
            0 { $icon = "🏠" }
            1 { $icon = "🏢" }
            2 { $icon = "🏫" }
            3 { $icon = "💻" }
            4 { $icon = "🖥️" }
            5 { $icon = "🗄️" }
            6 { $icon = "⚙️" }
            7 { $icon = "🔬" }
            8 { $icon = "🧠" }
            9 {
                if ($isInteractive) {
                    $custom = Read-Host "Enter custom emoji"
                    if ($custom) { $icon = $custom }
                }
            }
        }

        $icon = ($icon -split '\s+')[0]

        # ------------------------------------------------------------
        # Persist
        # ------------------------------------------------------------

        if (-not (Test-Path -LiteralPath $configDir)) {
            New-Item -ItemType Directory -Path $configDir -Force | Out-Null
        }

        $persist = @{
            Name       = $name
            Icon       = $icon
            ModuleRoot = $moduleRoot
        }

        $persist |
            ConvertTo-Json -Depth 5 |
            Set-Content -LiteralPath $configFile

        Write-Host ""
        Write-Host "✔ Enrollment completed" -ForegroundColor Green

        Write-Host "[Probe] Resolve-PulseEnrollment END" -ForegroundColor Cyan

        return [pscustomobject]@{
            ComputerName = $computerName
            Name         = $name
            Icon         = $icon
            ModuleRoot   = $moduleRoot
            IsEnrolled   = $true
        }
    }
    catch {
        throw "[PulseAI] Enrollment failed: $($_.Exception.Message)"
    }
}
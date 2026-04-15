# =================================
# PulseAI Interactive Helpers
# =================================

function Read-PulseMenuSelection {
    param(
        [Parameter(Mandatory)]
        [string]$Title,

        [Parameter(Mandatory)]
        [string[]]$Options,

        [int]$DefaultIndex = 0
    )

    if (-not ($Host.UI -and $Host.UI.RawUI)) {
        return $DefaultIndex
    }

    if (-not $Options -or $Options.Count -eq 0) {
        return $DefaultIndex
    }

    $index = [Math]::Max(0, [Math]::Min($DefaultIndex, $Options.Count - 1))

    $previousCursorState = $true
    try { $previousCursorState = [Console]::CursorVisible } catch {}

    try {
        try { [Console]::CursorVisible = $false } catch {}

        while ($true) {

            Write-Host ""
            Write-Host $Title -ForegroundColor Cyan

            for ($i = 0; $i -lt $Options.Count; $i++) {
                if ($i -eq $index) {
                    Write-Host (" ❯ " + $Options[$i]) -ForegroundColor Green
                }
                else {
                    Write-Host ("   " + $Options[$i])
                }
            }

            $key = [Console]::ReadKey($true)

            switch ($key.Key) {
                'UpArrow'   { if ($index -gt 0) { $index-- } }
                'DownArrow' { if ($index -lt ($Options.Count - 1)) { $index++ } }
                'Enter'     { return $index }
                'Escape'    { return $DefaultIndex }
            }

            $targetTop = [Math]::Max(0, [Console]::CursorTop - ($Options.Count + 2))
            try { [Console]::SetCursorPosition(0, $targetTop) } catch {}
        }
    }
    finally {
        try { [Console]::CursorVisible = $previousCursorState } catch {}
    }
}
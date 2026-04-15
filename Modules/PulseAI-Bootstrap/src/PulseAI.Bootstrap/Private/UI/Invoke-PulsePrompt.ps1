function Invoke-PulsePrompt {

    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [ValidateSet("Text", "Menu")]
        [string]$Type,

        [Parameter(Mandatory)]
        [string]$Title,

        [string[]]$Options,

        [string]$Default
    )

    # ------------------------------------------------------------
    # Non-interactive fallback
    # ------------------------------------------------------------

    $isInteractive =
        (-not $env:CI) -and
        ($Host.UI -and $Host.UI.RawUI)

    if (-not $isInteractive) {
        return $Default
    }

    # ------------------------------------------------------------
    # Prompt types
    # ------------------------------------------------------------

    switch ($Type) {

        "Text" {

            $input = Read-Host $Title

            if ([string]::IsNullOrWhiteSpace($input)) {
                return $Default
            }

            return $input.Trim()
        }

        "Menu" {

            if (-not $Options -or $Options.Count -eq 0) {
                return $Default
            }

            $index = Read-PulseMenuSelection `
                -Title $Title `
                -Options $Options `
                -DefaultIndex 0

            return $Options[$index]
        }
    }
}
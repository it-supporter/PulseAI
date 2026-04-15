@{

    # ============================================
    # PulseAI.Bootstrap — Module Manifest
    # ============================================

    # --------------------------------------------------
    # Module Identity
    # --------------------------------------------------

    RootModule           = 'PulseAI.Bootstrap.psm1'
    ModuleVersion        = '0.2.0'

    GUID                 = '7f5f0a7c-8b63-4c5f-9f6e-5c8e7e4e5a6c'

    Author               = 'Henrik Burchardt'
    CompanyName          = 'Reservehjernen'

    Description          = 'PulseAI Bootstrap module responsible for deterministic runtime initialization.'

    PowerShellVersion    = '7.6'

    CompatiblePSEditions = @(
        'Core'
    )

    # --------------------------------------------------
    # Platform Dependencies
    # --------------------------------------------------
    #
    # IMPORTANT
    #
    # Bootstrap must NOT depend on other PulseAI modules.
    #
    # It is responsible for initializing the runtime entry.
    #
    # Therefore RequiredModules must remain empty.
    #

    RequiredModules      = @()

    # --------------------------------------------------
    # Exported API (STRICT)
    # --------------------------------------------------

    FunctionsToExport    = @(
        'Invoke-PulseBootstrap'
    )

    CmdletsToExport      = @()

    VariablesToExport    = @()

    AliasesToExport      = @()

    # --------------------------------------------------
    # Module Metadata
    # --------------------------------------------------

    PrivateData          = @{

        PSData  = @{

            Tags       = @(
                'PulseAI',
                'Bootstrap',
                'Runtime',
                'Platform'
            )

            ProjectUri = 'https://github.com/reservehjernen/PulseAI'

            LicenseUri = 'https://www.apache.org/licenses/LICENSE-2.0'

        }

        PulseAI = @{

            ModuleRole        = 'bootstrap'

            BootstrapStage    = 1

            DeterministicLoad = $true

        }

    }

}
@{

    RootModule           = 'PulseAI.Discovery.psm1'
    ModuleVersion        = '0.1.0'

    GUID                 = 'b2c0c1c3-8c55-4a6c-9a2d-222222222222'

    Author               = 'Henrik Burchardt'
    CompanyName          = 'Reservehjernen'

    Description          = 'PulseAI Discovery module responsible for module discovery.'

    PowerShellVersion    = '7.6'

    CompatiblePSEditions = @('Core')

    RequiredModules      = @()

    FunctionsToExport    = @(
        'Invoke-PulseDiscovery'
    )

    CmdletsToExport      = @()
    VariablesToExport    = @()
    AliasesToExport      = @()

    PrivateData = @{

        PSData = @{

            Tags       = @('PulseAI','Discovery')
            ProjectUri = 'https://github.com/it-supporter/PulseAI-Discovery'
            LicenseUri = 'https://www.apache.org/licenses/LICENSE-2.0'
        }

        PulseAI = @{

            ModuleRole        = 'discovery'
            BootstrapStage    = 2
            DeterministicLoad = $true
        }
    }
}
@{

    RootModule           = 'PulseAI.Runtime.psm1'
    ModuleVersion        = '0.1.0'

    GUID                 = 'b2c0c1c3-8c55-4a6c-9a2d-111111111111'

    Author               = 'Henrik Burchardt'
    CompanyName          = 'Reservehjernen'

    Description          = 'PulseAI Runtime module responsible for system execution.'

    PowerShellVersion    = '7.6'

    CompatiblePSEditions = @('Core')

    RequiredModules      = @()

    FunctionsToExport    = @(
        'Start-PulseRuntime'
        'Invoke-PulseCapability'
    )

    CmdletsToExport      = @()
    VariablesToExport    = @()
    AliasesToExport      = @()

    PrivateData = @{

        PSData = @{

            Tags       = @('PulseAI','Runtime','Execution')
            ProjectUri = 'https://github.com/it-supporter/PulseAI-Runtime'
            LicenseUri = 'https://www.apache.org/licenses/LICENSE-2.0'
        }

        PulseAI = @{

            ModuleRole        = 'runtime'
            BootstrapStage    = 3
            DeterministicLoad = $true
        }
    }
}
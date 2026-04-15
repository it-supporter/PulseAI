function Invoke-PulseTestCapability {
    param(
        [hashtable]$Context,
        [hashtable]$InputObject
    )

    return @{
        Message = "PCS is working"
        Module  = "PulseAI.Tools"
        Time    = (Get-Date).ToString("o")
    }
}
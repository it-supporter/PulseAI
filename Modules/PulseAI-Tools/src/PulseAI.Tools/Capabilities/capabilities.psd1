@{
    Module = 'PulseAI.Tools'

    Capabilities = @(
        @{
            Namespace  = 'PulseAI.Tools'
            Name       = 'Test'
            Version    = '1'

            Type       = 'Query'

            # --------------------------------------------------
            # Transitional types (valid for hybrid mode)
            # --------------------------------------------------

            InputType  = 'Hashtable'
            OutputType = 'Hashtable'

            # --------------------------------------------------
            # Execution binding
            # --------------------------------------------------

            Handler    = 'Invoke-PulseTestCapability'
        }
    )
}
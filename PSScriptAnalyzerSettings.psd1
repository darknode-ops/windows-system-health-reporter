@{
    Severity = @('Error', 'Warning')
    ExcludeRules = @()
    Rules = @{
        PSUseApprovedVerbs = @{ Enable = $true }
        PSAvoidUsingWriteHost = @{ Enable = $false }
        PSUseShouldProcessForStateChangingFunctions = @{ Enable = $true }
    }
}

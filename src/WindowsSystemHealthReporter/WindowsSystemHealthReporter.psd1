@{
    RootModule        = 'WindowsSystemHealthReporter.psm1'
    ModuleVersion     = '1.0.0'
    GUID              = '6b7f5e51-8c6b-4c8b-9b7a-5a8e7e2d41c3'
    Author            = 'Windows System Health Reporter Contributors'
    Description       = 'Read-only Windows system inventory and health reporting.'
    PowerShellVersion = '5.1'
    FunctionsToExport = @(
        'Get-WindowsSystemHealth',
        'Get-WindowsHardwareInfo',
        'Get-WindowsPerformance',
        'Get-WindowsStorageInfo',
        'New-WindowsHealthReport'
    )
    CmdletsToExport   = @()
    VariablesToExport = @()
    AliasesToExport   = @()
    PrivateData       = @{
        PSData = @{
            Tags = @('Windows', 'PowerShell', 'Diagnostics', 'SystemHealth')
        }
    }
}

$privateFiles = @('Logging.ps1', 'Helpers.ps1', 'HealthAnalysis.ps1')
foreach ($file in $privateFiles) {
    . (Join-Path $PSScriptRoot "Private/$file")
}
$publicFiles = @(
    'Get-WindowsSystemHealth.ps1',
    'Get-WindowsHardwareInfo.ps1',
    'Get-WindowsPerformance.ps1',
    'Get-WindowsStorageInfo.ps1',
    'New-WindowsHealthReport.ps1'
)
foreach ($file in $publicFiles) {
    . (Join-Path $PSScriptRoot "Public/$file")
}
Export-ModuleMember -Function @(
    'Get-WindowsSystemHealth',
    'Get-WindowsHardwareInfo',
    'Get-WindowsPerformance',
    'Get-WindowsStorageInfo',
    'New-WindowsHealthReport'
)

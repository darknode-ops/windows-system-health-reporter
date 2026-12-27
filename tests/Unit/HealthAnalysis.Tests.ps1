BeforeAll {
    . "$PSScriptRoot/../../src/WindowsSystemHealthReporter/Private/Helpers.ps1"
    . "$PSScriptRoot/../../src/WindowsSystemHealthReporter/Private/HealthAnalysis.ps1"
}
Describe 'ConvertTo-HealthStatus' {
    It 'returns Healthy below warning threshold' {
        ConvertTo-HealthStatus -Value 50 -WarningAt 85 -CriticalAt 95 | Should -Be 'Healthy'
    }
    It 'returns Warning at warning threshold' {
        ConvertTo-HealthStatus -Value 85 -WarningAt 85 -CriticalAt 95 | Should -Be 'Warning'
    }
    It 'returns Critical at critical threshold' {
        ConvertTo-HealthStatus -Value 95 -WarningAt 85 -CriticalAt 95 | Should -Be 'Critical'
    }
}

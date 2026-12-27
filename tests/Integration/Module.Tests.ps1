BeforeAll {
    Import-Module "$PSScriptRoot/../../src/WindowsSystemHealthReporter/WindowsSystemHealthReporter.psd1" -Force
}
Describe 'WindowsSystemHealthReporter module' {
    It 'exports the documented public functions' {
        (Get-Command -Module WindowsSystemHealthReporter).Name | Should -Contain 'Get-WindowsSystemHealth'
        (Get-Command -Module WindowsSystemHealthReporter).Name | Should -Contain 'New-WindowsHealthReport'
    }
}

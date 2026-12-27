[CmdletBinding()]
param(
    [string]$OutputDirectory = (Join-Path $HOME 'Documents\WindowsSystemHealthReports')
)
$modulePath = Join-Path $PSScriptRoot '../src/WindowsSystemHealthReporter/WindowsSystemHealthReporter.psd1'
Import-Module $modulePath -Force -ErrorAction Stop
$result = New-WindowsHealthReport -OutputDirectory $OutputDirectory -Format Both
$result.Files | ForEach-Object { Write-Host "Report created: $_" }

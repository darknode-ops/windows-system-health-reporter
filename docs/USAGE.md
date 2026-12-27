# Usage

```powershell
Import-Module .\src\WindowsSystemHealthReporter\WindowsSystemHealthReporter.psd1 -Force

# Return structured diagnostic data
$health = Get-WindowsSystemHealth

# Generate HTML and JSON reports
New-WindowsHealthReport -OutputDirectory "$HOME\Documents\HealthReports" -Format Both

# Generate only JSON
New-WindowsHealthReport -Format JSON
```

CPU load is a point-in-time CIM value, not a sustained average. Missing CIM values are represented as null/empty rather than fabricated. The tool is diagnostic and does not repair, modify, or update Windows.

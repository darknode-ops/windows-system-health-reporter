# Installation

## Requirements
- Windows 10/11 or Windows Server with CIM/WMI support.
- Windows PowerShell 5.1 or PowerShell 7.x on Windows.
- No third-party runtime dependency for core collection.

## Import from a local checkout
```powershell
Import-Module .\src\WindowsSystemHealthReporter\WindowsSystemHealthReporter.psd1 -Force
Get-Command -Module WindowsSystemHealthReporter
```

Run read-only collection as a standard user first. Some inventory fields may be unavailable depending on permissions, hardware, or CIM provider health.

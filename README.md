# Windows System Health Reporter

A PowerShell-based Windows diagnostic and reporting utility that collects essential system information and generates structured HTML and JSON health reports.

Designed for Windows administrators, system engineers, and IT support professionals.

## 1. Features

- **Operating System:** Windows edition, version, build, architecture, and uptime.
- **Hardware:** Manufacturer, model, BIOS, and installed memory.
- **Processor:** CPU name, manufacturer, cores, logical processors, and maximum clock speed.
- **Performance:** CPU utilization and memory usage.
- **Storage:** Drive letters, file systems, total capacity, and available disk space.
- **Health Findings:** Structured diagnostic findings when available.
- **Reporting:** Human-readable HTML tables and structured JSON output.
- **Error Handling:** Report-generation error handling and validation.

## 2. Prerequisites

| Requirement | Details |
|---|---|
| Operating System | Windows 10 / Windows 11 |
| PowerShell | Windows PowerShell 5.1 or later |
| PowerShell Modules | Windows built-in CIM and management functionality |
| Permissions | Standard user for supported read-only queries; some information may require elevated privileges |
| Internet | Not required for normal report generation |
| Storage | Sufficient space for generated HTML and JSON reports |
| Browser | Microsoft Edge, Chrome, or another modern browser for viewing HTML reports |

**Note:** PowerShell 7 compatibility should be validated separately. Windows Server compatibility should also be tested before being advertised as supported.

## 3. Repository Structure

```text
windows-system-health-reporter/
│
├── src/
│   └── WindowsSystemHealthReporter/
│       ├── WindowsSystemHealthReporter.psm1
│       ├── WindowsSystemHealthReporter.psd1
│       ├── Private/
│       ├── Public/
│       └── Templates/
│
├── tests/
│   ├── Unit/
│   ├── Integration/
│   └── TestData/
│
├── docs/
├── examples/
│   └── Basic-HealthReport.ps1
│
├── .github/
│   └── workflows/
│
├── .gitignore
├── CHANGELOG.md
├── CONTRIBUTING.md
├── LICENSE
├── PSScriptAnalyzerSettings.psd1
├── README.md
└── SECURITY.md
```

## 4. Installation

### Step 1: Download the repository

Clone the repository:

```powershell
git clone https://github.com/YOUR-GITHUB-USERNAME/windows-system-health-reporter.git
```

Alternatively, download the repository as a ZIP from GitHub and extract it.

### Step 2: Open PowerShell

Navigate to the project directory:

```powershell
Set-Location "C:\Project\windows-system-health-reporter"
```

Replace the path with your actual extraction location.

### Step 3: Check PowerShell version

```powershell
$PSVersionTable
```

The recommended baseline is Windows PowerShell 5.1.

### Step 4: Check execution policy

```powershell
Get-ExecutionPolicy -List
```

If your local execution policy prevents loading the module, you can temporarily allow scripts in the current PowerShell process:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
```

This setting applies only to the current PowerShell process. It does not override organizational Group Policy restrictions.

### Step 5: Import the module

```powershell
$ModulePath = ".\src\WindowsSystemHealthReporter\WindowsSystemHealthReporter.psd1"

Test-Path $ModulePath

Import-Module $ModulePath -Force -Verbose
```

### Step 6: Verify available commands

```powershell
Get-Command -Module WindowsSystemHealthReporter
```

Expected public commands:

```text
Get-WindowsSystemHealth
Get-WindowsHardwareInfo
Get-WindowsPerformance
Get-WindowsStorageInfo
New-WindowsHealthReport
```

## 5. Usage Guide

### A. Collect overall system health

```powershell
Get-WindowsSystemHealth | Format-List
```

Collects the overall diagnostic data.

### B. Collect hardware information

```powershell
Get-WindowsHardwareInfo | Format-List
```

Displays manufacturer, model, BIOS, memory, and processor information.

### C. Collect CPU and memory information

```powershell
Get-WindowsPerformance | Format-List
```

Displays CPU utilization and memory metrics.

**Note:** CPU utilization is a CIM snapshot, not a sustained performance average.

### D. Collect storage information

```powershell
Get-WindowsStorageInfo | Format-Table -AutoSize
```

Displays available storage information for detected drives.

## 6. Generate Health Reports

### Generate both HTML and JSON reports

```powershell
$Output = Join-Path $HOME "Documents\WindowsHealthReports"

$Report = New-WindowsHealthReport `
    -OutputDirectory $Output `
    -Format Both

$Report.Files
```

### Generate HTML only

```powershell
New-WindowsHealthReport `
    -OutputDirectory "$HOME\Documents\WindowsHealthReports" `
    -Format HTML
```

### Generate JSON only

```powershell
New-WindowsHealthReport `
    -OutputDirectory "$HOME\Documents\WindowsHealthReports" `
    -Format JSON
```

### Open the generated HTML report

```powershell
$Output = Join-Path $HOME "Documents\WindowsHealthReports"

$LatestReport = Get-ChildItem $Output -Filter "*.html" |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

if ($LatestReport) {
    Invoke-Item $LatestReport.FullName
}
else {
    Write-Warning "No HTML report found."
}
```

## 7. Expected Report Structure

The HTML report organizes collected information into separate tables.

| Section | Description |
|---|---|
| 01. Operating System | Edition, version, build, architecture, uptime |
| 02. Hardware | Manufacturer, model, BIOS, installed RAM |
| 03. Processor | CPU details and core information |
| 04. Performance | CPU and memory utilization |
| 05. Storage | Drive capacity and available space |
| 06. Health Findings | Diagnostic findings and recommendations |

### Generated files

```text
Documents/
└── WindowsHealthReports/
    ├── COMPUTERNAME-HealthReport-TIMESTAMP.html
    └── COMPUTERNAME-HealthReport-TIMESTAMP.json
```

- **HTML:** Designed for administrators to read and review.
- **JSON:** Designed for structured data processing and automation.

## 8. Run the Example Script

The repository includes an example script:

```powershell
.\examples\Basic-HealthReport.ps1
```

To specify a different output directory:

```powershell
.\examples\Basic-HealthReport.ps1 `
    -OutputDirectory "C:\Reports\WindowsHealth"
```

## 9. Troubleshooting

### Problem 1: Scripts are disabled

Error:

```text
running scripts is disabled on this system
```

Solution:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
```

Retry module import.

### Problem 2: Module not found

Verify the module manifest:

```powershell
Test-Path ".\src\WindowsSystemHealthReporter\WindowsSystemHealthReporter.psd1"
```

If the result is `False`, check your project directory and extraction path.

### Problem 3: Command not recognized

Check whether the module imported successfully:

```powershell
Get-Module WindowsSystemHealthReporter
```

Then check exported commands:

```powershell
Get-Command -Module WindowsSystemHealthReporter
```

### Problem 4: Report generation fails

Run the command with verbose output:

```powershell
New-WindowsHealthReport `
    -OutputDirectory "$HOME\Documents\WindowsHealthReports" `
    -Format Both `
    -Verbose
```

Check that the output directory is writable and inspect the complete PowerShell error message.

### Problem 5: Some hardware information is unavailable

Certain CIM/WMI properties may not be exposed by every device or hardware manufacturer. Missing information may therefore appear as `N/A` or an empty result.

## 10. Security and Privacy

- The project is intended for diagnostic information collection.
- Review generated reports before sharing them publicly.
- Reports can contain computer names, hardware identifiers, operating system information, and storage details.
- Do not commit personal system reports, private logs, credentials, or sensitive device information to GitHub.
- Review PowerShell scripts before execution.
- The execution policy is not a security boundary.

## 11. Development and Testing

Install Pester:

```powershell
Install-Module Pester -MinimumVersion 5.0 -Scope CurrentUser -Force
```

Install PSScriptAnalyzer:

```powershell
Install-Module PSScriptAnalyzer -Scope CurrentUser -Force
```

Run the test suite:

```powershell
Invoke-Pester .\tests -Output Detailed
```

Run static analysis:

```powershell
Invoke-ScriptAnalyzer `
    -Path .\src `
    -Recurse `
    -Settings .\PSScriptAnalyzerSettings.psd1
```

Review test results and analyzer findings before publishing a release.

## 12. Project Goals

This project aims to demonstrate practical PowerShell engineering through:

- Windows system administration.
- Hardware and operating system diagnostics.
- Resource monitoring.
- Structured data collection.
- HTML and JSON report generation.
- Modular PowerShell development.
- IT automation and troubleshooting.

## 13. License

This project is distributed under the MIT License. See [LICENSE](LICENSE) for details.

## 14. Author

Developed as a practical Windows administration and PowerShell automation project.

**GitHub:** [darknode-ops]([https://github.com/darknode-ops])

If you find this project useful, consider giving the repository a ⭐ on GitHub.

---

If you find this project useful, consider giving the repository a ⭐ on GitHub.

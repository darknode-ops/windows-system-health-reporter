
function New-WindowsHealthReport {
    [CmdletBinding()]
    param(
        [string]$OutputDirectory = (
            Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'WindowsSystemHealthReports'
        ),

        [ValidateSet('HTML', 'JSON', 'Both')]
        [string]$Format = 'Both'
    )

    $ErrorActionPreference = 'Stop'

    try {
        if (-not (Test-Path -LiteralPath $OutputDirectory)) {
            New-Item -Path $OutputDirectory -ItemType Directory -Force |
                Out-Null
        }

        $timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
        $baseName = '{0}-HealthReport-{1}' -f $env:COMPUTERNAME, $timestamp

        $data = Get-WindowsSystemHealth

        $written = [System.Collections.Generic.List[string]]::new()

        # HTML encoding prevents report data from being interpreted as HTML.
        $encode = {
            param($Value)

            if ($null -eq $Value -or [string]::IsNullOrWhiteSpace([string]$Value)) {
                return 'N/A'
            }

            return [System.Net.WebUtility]::HtmlEncode([string]$Value)
        }

        # Format values consistently for the HTML report.
        $formatValue = {
            param($Value)

            if ($null -eq $Value) {
                return 'N/A'
            }

            if ($Value -is [datetime]) {
                return $Value.ToString('dd MMM yyyy HH:mm:ss')
            }

            return [string]$Value
        }

        # Build reusable HTML tables.
        $buildTable = {
            param(
                [object[]]$Rows,
                [object[]]$Columns
            )

            $html = [System.Text.StringBuilder]::new()

            [void]$html.AppendLine('<table>')
            [void]$html.AppendLine('<thead><tr>')

            foreach ($column in $Columns) {
                [void]$html.AppendLine(
                    '<th>{0}</th>' -f (& $encode $column.Label)
                )
            }

            [void]$html.AppendLine('</tr></thead>')
            [void]$html.AppendLine('<tbody>')

            if (@($Rows).Count -eq 0) {
                [void]$html.AppendLine(
                    '<tr><td colspan="{0}">No data available</td></tr>' -f $Columns.Count
                )
            }
            else {
                foreach ($row in $Rows) {
                    [void]$html.AppendLine('<tr>')

                    foreach ($column in $Columns) {
                        $value = $row.($column.Property)
                        $formatted = & $formatValue $value

                        [void]$html.AppendLine(
                            '<td>{0}</td>' -f (& $encode $formatted)
                        )
                    }

                    [void]$html.AppendLine('</tr>')
                }
            }

            [void]$html.AppendLine('</tbody></table>')

            return $html.ToString()
        }

        # Convert memory from bytes to GB.
        $memoryGB = if ($data.Hardware.TotalPhysicalMemoryBytes) {
            [math]::Round(
                ([double]$data.Hardware.TotalPhysicalMemoryBytes / 1GB),
                2
            )
        }
        else {
            $null
        }

        # Prepare report sections.
        $osRows = @(
            [pscustomobject]@{
                Property = 'Value'
                Value = $data.OperatingSystem.Caption
            }
            [pscustomobject]@{
                Property = 'Value'
                Value = $data.OperatingSystem.Version
            }
            [pscustomobject]@{
                Property = 'Value'
                Value = $data.OperatingSystem.BuildNumber
            }
            [pscustomobject]@{
                Property = 'Value'
                Value = $data.OperatingSystem.Architecture
            }
            [pscustomobject]@{
                Property = 'Value'
                Value = $data.OperatingSystem.LastBootTime
            }
            [pscustomobject]@{
                Property = 'Value'
                Value = $data.OperatingSystem.UptimeDays
            }
        )

        $osLabels = @(
            'Operating System',
            'Version',
            'Build Number',
            'Architecture',
            'Last Boot Time',
            'Uptime (Days)'
        )

        $osHtml = [System.Text.StringBuilder]::new()
        for ($i = 0; $i -lt $osRows.Count; $i++) {
            $label = & $encode $osLabels[$i]
            $value = & $formatValue $osRows[$i].Value
            $value = & $encode $value

            [void]$osHtml.AppendLine(
                "<tr><th>$label</th><td>$value</td></tr>"
            )
        }

        $osTable = @"
<table>
<thead><tr><th>Property</th><th>Value</th></tr></thead>
<tbody>
$($osHtml.ToString())
</tbody>
</table>
"@

        $hardwareRows = @(
            [pscustomobject]@{
                Component = 'Manufacturer'
                Value = $data.Hardware.Manufacturer
            }
            [pscustomobject]@{
                Component = 'Model'
                Value = $data.Hardware.Model
            }
            [pscustomobject]@{
                Component = 'Domain / Workgroup'
                Value = $data.Hardware.Domain
            }
            [pscustomobject]@{
                Component = 'BIOS Manufacturer'
                Value = $data.Hardware.BIOSManufacturer
            }
            [pscustomobject]@{
                Component = 'BIOS Version'
                Value = $data.Hardware.BIOSVersion
            }
            [pscustomobject]@{
                Component = 'Installed RAM (GB)'
                Value = $memoryGB
            }
        )

        $hardwareTable = & $buildTable $hardwareRows @(
            @{ Label = 'Component'; Property = 'Component' }
            @{ Label = 'Value'; Property = 'Value' }
        )

        $processorRows = @($data.Hardware.Processors)

        $processorTable = & $buildTable $processorRows @(
            @{ Label = 'Processor'; Property = 'Name' }
            @{ Label = 'Manufacturer'; Property = 'Manufacturer' }
            @{ Label = 'Cores'; Property = 'Cores' }
            @{ Label = 'Logical Processors'; Property = 'LogicalProcessors' }
            @{ Label = 'Max Clock (MHz)'; Property = 'MaxClockMHz' }
        )

        $performanceRows = @(
            [pscustomobject]@{
                Metric = 'CPU Utilization (%)'
                Value = $data.Performance.CpuLoadPercent
            }
            [pscustomobject]@{
                Metric = 'Total Memory (MB)'
                Value = $data.Performance.MemoryTotalMB
            }
            [pscustomobject]@{
                Metric = 'Available Memory (MB)'
                Value = $data.Performance.MemoryAvailableMB
            }
            [pscustomobject]@{
                Metric = 'Memory Used (%)'
                Value = $data.Performance.MemoryUsedPercent
            }
        )

        $performanceTable = & $buildTable $performanceRows @(
            @{ Label = 'Metric'; Property = 'Metric' }
            @{ Label = 'Value'; Property = 'Value' }
        )

        $storageTable = & $buildTable @($data.Storage) @(
            @{ Label = 'Drive'; Property = 'DeviceID' }
            @{ Label = 'Volume'; Property = 'VolumeName' }
            @{ Label = 'File System'; Property = 'FileSystem' }
            @{ Label = 'Total Size (GB)'; Property = 'SizeGB' }
            @{ Label = 'Free Space (GB)'; Property = 'FreeGB' }
            @{ Label = 'Free Space (%)'; Property = 'FreePercent' }
        )

        $findingsTable = & $buildTable @($data.Findings) @(
            @{ Label = 'Component'; Property = 'Component' }
            @{ Label = 'Status'; Property = 'Status' }
            @{ Label = 'Finding'; Property = 'Message' }
            @{ Label = 'Recommendation'; Property = 'Recommendation' }
        )

        $cpuNote = & $encode $data.Performance.CpuSampleNote
        $computerName = & $encode $data.ComputerName
        $generatedAt = & $formatValue $data.GeneratedAt
        $generatedAt = & $encode $generatedAt

        # Generate JSON report.
        if ($Format -in @('JSON', 'Both')) {
            $jsonPath = Join-Path $OutputDirectory "$baseName.json"

            $data |
                ConvertTo-Json -Depth 8 |
                Set-Content -LiteralPath $jsonPath -Encoding UTF8

            $written.Add($jsonPath)
        }

        # Generate formatted HTML report.
        if ($Format -in @('HTML', 'Both')) {
            $htmlPath = Join-Path $OutputDirectory "$baseName.html"

            $html = @"
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Windows System Health Report</title>

<style>
* {
    box-sizing: border-box;
}

body {
    margin: 0;
    padding: 30px;
    background: #f1f5f9;
    color: #1e293b;
    font-family: Segoe UI, Arial, sans-serif;
}

.container {
    max-width: 1200px;
    margin: auto;
    background: #ffffff;
    padding: 30px;
    border-radius: 12px;
    box-shadow: 0 4px 18px rgba(0,0,0,0.06);
}

header {
    border-bottom: 3px solid #2563eb;
    padding-bottom: 18px;
    margin-bottom: 25px;
}

h1 {
    color: #1d4ed8;
    margin-bottom: 8px;
}

h2 {
    color: #1e40af;
    font-size: 19px;
    margin-top: 35px;
    border-left: 4px solid #2563eb;
    padding-left: 12px;
}

.subtitle {
    color: #64748b;
    font-size: 13px;
}

table {
    width: 100%;
    border-collapse: collapse;
    margin-top: 12px;
    background: white;
}

th, td {
    border: 1px solid #e2e8f0;
    padding: 12px;
    text-align: left;
    font-size: 13px;
    overflow-wrap: anywhere;
}

thead th {
    background: #1e40af;
    color: white;
}

tbody tr:nth-child(even) {
    background: #f8fafc;
}

tbody tr:hover {
    background: #eff6ff;
}

.note {
    margin-top: 12px;
    padding: 12px;
    background: #eff6ff;
    border-left: 4px solid #2563eb;
    font-size: 12px;
    color: #334155;
}

.footer {
    margin-top: 35px;
    padding-top: 15px;
    border-top: 1px solid #e2e8f0;
    color: #64748b;
    font-size: 12px;
}

@media print {
    body {
        background: white;
        padding: 0;
    }

    .container {
        box-shadow: none;
        max-width: 100%;
    }

    h2 {
        page-break-after: avoid;
    }

    table {
        page-break-inside: auto;
    }

    tr {
        page-break-inside: avoid;
    }
}
</style>
</head>

<body>
<div class="container">

<header>
    <h1>Windows System Health Report</h1>
    <div class="subtitle">Computer: $computerName</div>
    <div class="subtitle">Generated: $generatedAt</div>
</header>

<h2>01. Operating System Information</h2>
$osTable

<h2>02. Hardware Information</h2>
$hardwareTable

<h2>03. Processor Information</h2>
$processorTable

<h2>04. System Performance</h2>
$performanceTable

<div class="note">
    CPU measurement: $cpuNote
</div>

<h2>05. Storage Information</h2>
$storageTable

<h2>06. Health Findings</h2>
$findingsTable

<div class="footer">
    Windows System Health Reporter | Read-only diagnostic report
</div>

</div>
</body>
</html>
"@

            Set-Content -LiteralPath $htmlPath -Value $html -Encoding UTF8

            $written.Add($htmlPath)
        }

        [pscustomobject]@{
            ComputerName = $env:COMPUTERNAME
            GeneratedAt = $data.GeneratedAt
            Files = $written.ToArray()
            Data = $data
        }
    }
    catch {
        Write-Error "Report generation failed: $($_.Exception.Message)"
        throw
    }
}

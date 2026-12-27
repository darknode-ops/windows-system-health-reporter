function New-WindowsHealthReport {
    [CmdletBinding()]
    param(
        [string]$OutputDirectory = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'WindowsSystemHealthReports'),
        [ValidateSet('HTML', 'JSON', 'Both')][string]$Format = 'Both'
    )
    $ErrorActionPreference = 'Stop'
    if (-not (Test-Path -LiteralPath $OutputDirectory)) {
        New-Item -Path $OutputDirectory -ItemType Directory -Force | Out-Null
    }
    $timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    $baseName = '{0}-HealthReport-{1}' -f $env:COMPUTERNAME, $timestamp
    $data = Get-WindowsSystemHealth
    $written = [System.Collections.Generic.List[string]]::new()

    if ($Format -in @('JSON', 'Both')) {
        $jsonPath = Join-Path $OutputDirectory "$baseName.json"
        $data | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $jsonPath -Encoding UTF8
        $written.Add($jsonPath)
    }
    if ($Format -in @('HTML', 'Both')) {
        $htmlPath = Join-Path $OutputDirectory "$baseName.html"
        $json = $data | ConvertTo-Json -Depth 8
        $encoded = [System.Net.WebUtility]::HtmlEncode($json)
        $html = @"
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Windows System Health Report</title>
<style>
body{font-family:Segoe UI,Arial,sans-serif;margin:2rem;line-height:1.5;color:#172033}
h1{color:#174a7e}pre{white-space:pre-wrap;overflow-wrap:anywhere;background:#f3f5f8;padding:1rem;border-radius:8px}
small{color:#596579}
</style>
</head>
<body>
<h1>Windows System Health Report</h1>
<small>Generated: $([System.Net.WebUtility]::HtmlEncode([string]$data.GeneratedAt))</small>
<h2>Structured diagnostic data</h2>
<pre>$encoded</pre>
</body>
</html>
"@
        Set-Content -LiteralPath $htmlPath -Value $html -Encoding UTF8
        $written.Add($htmlPath)
    }
    [pscustomobject]@{ ComputerName = $env:COMPUTERNAME; GeneratedAt = $data.GeneratedAt; Files = $written.ToArray(); Data = $data }
}

function Get-HealthAssessment {
    [CmdletBinding()]
    param([Parameter(Mandatory)]$Data)

    $findings = [System.Collections.Generic.List[object]]::new()
    foreach ($disk in @($Data.Storage)) {
        if ($null -ne $disk.FreePercent) {
            $status = ConvertTo-HealthStatus -Value (100 - [double]$disk.FreePercent) -WarningAt 85 -CriticalAt 95
            if ($status -ne 'Healthy') {
                $findings.Add([pscustomobject]@{
                    Component = "Disk $($disk.DeviceID)"
                    Status = $status
                    Message = "Free space is $([math]::Round($disk.FreePercent, 1))%."
                    Recommendation = 'Review disk usage and plan capacity remediation.'
                })
            }
        }
    }
    if ($Data.Performance.MemoryUsedPercent -ge 90) {
        $findings.Add([pscustomobject]@{
            Component = 'Memory'; Status = 'Warning'
            Message = "Memory utilization is $([math]::Round($Data.Performance.MemoryUsedPercent, 1))%."
            Recommendation = 'Review memory-intensive processes and available capacity.'
        })
    }
    return $findings.ToArray()
}

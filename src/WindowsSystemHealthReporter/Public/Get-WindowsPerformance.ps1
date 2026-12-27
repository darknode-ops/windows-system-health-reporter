function Get-WindowsPerformance {
    [CmdletBinding()]
    param()
    $os = Get-SafeCimInstance -ClassName Win32_OperatingSystem
    $cpu = @(Get-SafeCimInstance -ClassName Win32_Processor)
    $totalMemory = [double]$os.TotalVisibleMemorySize
    $freeMemory = [double]$os.FreePhysicalMemory
    $usedPercent = if ($totalMemory -gt 0) {
        [math]::Round((($totalMemory - $freeMemory) / $totalMemory) * 100, 2)
    } else { $null }

    $cpuLoad = if ($cpu.Count -gt 0) {
        $values = @($cpu | Where-Object { $null -ne $_.LoadPercentage } | ForEach-Object { [double]$_.LoadPercentage })
        if ($values.Count) { [math]::Round(($values | Measure-Object -Average).Average, 2) } else { $null }
    } else { $null }

    [pscustomobject]@{
        CpuLoadPercent = $cpuLoad
        MemoryTotalMB = if ($totalMemory) { [math]::Round($totalMemory / 1024, 2) } else { $null }
        MemoryAvailableMB = if ($freeMemory) { [math]::Round($freeMemory / 1024, 2) } else { $null }
        MemoryUsedPercent = $usedPercent
        CpuSampleNote = 'CPU load is a CIM snapshot; it is not a sustained performance average.'
    }
}

function Get-WindowsSystemHealth {
    [CmdletBinding()]
    param()
    $os = Get-SafeCimInstance -ClassName Win32_OperatingSystem
    $hardware = Get-WindowsHardwareInfo
    $performance = Get-WindowsPerformance
    $storage = @(Get-WindowsStorageInfo)
    $lastBoot = if ($os.LastBootUpTime) { [datetime]$os.LastBootUpTime } else { $null }
    $uptime = if ($lastBoot) { (Get-Date) - $lastBoot } else { $null }

    $data = [pscustomobject]@{
        GeneratedAt = Get-Date
        ComputerName = $env:COMPUTERNAME
        OperatingSystem = [pscustomobject]@{
            Caption = $os.Caption
            Version = $os.Version
            BuildNumber = $os.BuildNumber
            Architecture = $os.OSArchitecture
            LastBootTime = $lastBoot
            UptimeDays = if ($uptime) { [math]::Round($uptime.TotalDays, 2) } else { $null }
        }
        Hardware = $hardware
        Performance = $performance
        Storage = $storage
    }
    $data | Add-Member -NotePropertyName Findings -NotePropertyValue @(Get-HealthAssessment -Data $data)
    return $data
}

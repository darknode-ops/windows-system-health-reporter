function Get-WindowsStorageInfo {
    [CmdletBinding()]
    param()
    $disks = @(Get-SafeCimInstance -ClassName Win32_LogicalDisk)
    foreach ($disk in $disks | Where-Object { $_.DriveType -eq 3 }) {
        $size = [double]$disk.Size
        $free = [double]$disk.FreeSpace
        [pscustomobject]@{
            DeviceID = $disk.DeviceID
            VolumeName = $disk.VolumeName
            FileSystem = $disk.FileSystem
            SizeGB = if ($size -gt 0) { [math]::Round($size / 1GB, 2) } else { $null }
            FreeGB = if ($size -gt 0) { [math]::Round($free / 1GB, 2) } else { $null }
            FreePercent = if ($size -gt 0) { [math]::Round(($free / $size) * 100, 2) } else { $null }
        }
    }
}

function Get-WindowsHardwareInfo {
    [CmdletBinding()]
    param()
    $computer = Get-SafeCimInstance -ClassName Win32_ComputerSystem
    $bios = Get-SafeCimInstance -ClassName Win32_BIOS
    $processor = @(Get-SafeCimInstance -ClassName Win32_Processor)
    [pscustomobject]@{
        Manufacturer = $computer.Manufacturer
        Model = $computer.Model
        Domain = $computer.Domain
        TotalPhysicalMemoryBytes = [uint64]$computer.TotalPhysicalMemory
        BIOSManufacturer = $bios.Manufacturer
        BIOSVersion = ($bios.SMBIOSBIOSVersion -join ', ')
        Processors = @($processor | ForEach-Object {
            [pscustomobject]@{
                Name = $_.Name
                Manufacturer = $_.Manufacturer
                Cores = $_.NumberOfCores
                LogicalProcessors = $_.NumberOfLogicalProcessors
                MaxClockMHz = $_.MaxClockSpeed
            }
        })
    }
}

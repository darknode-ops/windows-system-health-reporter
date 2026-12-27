function Get-SafeCimInstance {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$ClassName,
        [string]$Namespace = 'root/cimv2'
    )
    try {
        Get-CimInstance -ClassName $ClassName -Namespace $Namespace -ErrorAction Stop
    }
    catch {
        Write-Verbose "CIM query '$ClassName' failed: $($_.Exception.Message)"
        $null
    }
}

function ConvertTo-HealthStatus {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][double]$Value,
        [Parameter(Mandatory)][double]$WarningAt,
        [Parameter(Mandatory)][double]$CriticalAt
    )
    if ($Value -ge $CriticalAt) { return 'Critical' }
    if ($Value -ge $WarningAt) { return 'Warning' }
    'Healthy'
}

function Write-HealthLog {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Message,
        [ValidateSet('INFO', 'WARNING', 'ERROR')][string]$Level = 'INFO',
        [string]$Path
    )
    $line = '{0} [{1}] {2}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Level, $Message
    if ($Path) {
        try { Add-Content -LiteralPath $Path -Value $line -Encoding UTF8 -ErrorAction Stop }
        catch { Write-Warning "Unable to write log file '$Path': $($_.Exception.Message)" }
    }
    Write-Verbose $line
}

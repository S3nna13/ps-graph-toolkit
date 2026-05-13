function Get-GTDeviceCompliance {
    <#
    .SYNOPSIS
        Returns compliance status for managed devices.
    .DESCRIPTION
        Aggregates compliance data and optionally exports to CSV.
    .PARAMETER NonCompliantOnly
        Show only non-compliant devices.
    .PARAMETER ExportPath
        Path to save CSV output.
    .EXAMPLE
        Get-GTDeviceCompliance -NonCompliantOnly
    .EXAMPLE
        Get-GTDeviceCompliance -ExportPath ./compliance.csv
    #>
    [CmdletBinding()]
    [OutputType([PSCustomObject[]])]
    param(
        [switch]$NonCompliantOnly,
        [string]$ExportPath
    )
    $uri = "https://graph.microsoft.com/v1.0/deviceManagement/managedDevices?$select=deviceName,complianceState,osVersion,operatingSystem,userPrincipalName,lastSyncDateTime"
    $results = Invoke-GraphRequest -Method GET -Uri $uri
    $compliant = ($results | Where-Object { $_.complianceState -eq 'compliant' }).Count
    $nonCompliant = ($results | Where-Object { $_.complianceState -eq 'noncompliant' }).Count
    $notEvaluated = ($results | Where-Object { $_.complianceState -eq 'notEvaluated' }).Count
    $total = $results.Count
    Write-Host "Total: $total | Compliant: $compliant | Non-compliant: $nonCompliant | Not evaluated: $notEvaluated" -ForegroundColor Cyan
    $output = $results | ForEach-Object {
        [PSCustomObject]@{
            DeviceName      = $_.deviceName
            ComplianceState = $_.complianceState
            OS              = $_.operatingSystem
            User            = $_.userPrincipalName
            LastSync        = $_.lastSyncDateTime
        }
    }
    if ($NonCompliantOnly) { $output = $output | Where-Object { $_.ComplianceState -eq 'noncompliant' } }
    if ($ExportPath) { $output | Export-Csv -Path $ExportPath -NoTypeInformation; Write-Host "Exported to $ExportPath" -ForegroundColor Green }
    return $output
}

function Get-GTSignInLogs {
    <#
    .SYNOPSIS
        Queries Azure AD sign-in logs with filters.
    .DESCRIPTION
        Retrieves sign-in logs filtered by user, date range, status, app, and risk level.
    .PARAMETER UserUPN
        Filter by user UPN.
    .PARAMETER DaysBack
        Number of days to look back (default: 7).
    .PARAMETER Status
        Filter by status: Success, Failure, All.
    .PARAMETER Application
        Filter by application name.
    .PARAMETER RiskLevel
        Filter by risk level.
    .PARAMETER ExportPath
        Path to save CSV output.
    .EXAMPLE
        Get-GTSignInLogs -DaysBack 7 -Status Failure
    #>
    [CmdletBinding()]
    [OutputType([PSCustomObject[]])]
    param(
        [string]$UserUPN,
        [int]$DaysBack = 7,
        [ValidateSet('Success','Failure','All')]
        [string]$Status = 'All',
        [string]$Application,
        [string]$RiskLevel,
        [string]$ExportPath
    )
    $startDate = (Get-Date).AddDays(-$DaysBack).ToString("yyyy-MM-ddTHH:mm:ssZ")
    $filter = @("createdDateTime ge $startDate")
    if ($UserUPN) { $filter += "userPrincipalName eq '$UserUPN'" }
    if ($Status -ne 'All') { $filter += "status/errorCode eq $(if ($Status -eq 'Success') { 0 } else { 'ne 0' })" }
    if ($Application) { $filter += "appDisplayName eq '$Application'" }
    if ($RiskLevel) { $filter += "riskLevelDuringSignIn eq '$RiskLevel'" }
    $filterStr = $filter -join ' and '
    $uri = "https://graph.microsoft.com/v1.0/auditLogs/signIns?$filter=$filterStr"
    $results = Invoke-GraphRequest -Method GET -Uri $uri
    $output = $results | ForEach-Object {
        [PSCustomObject]@{
            Timestamp   = $_.createdDateTime
            User        = $_.userPrincipalName
            App         = $_.appDisplayName
            Status      = if ($_.status.errorCode -eq 0) { 'Success' } else { 'Failure' }
            IPAddress   = $_.ipAddress
            Location    = "$($_.location.city), $($_.location.countryOrRegion)"
            DeviceName  = $_.deviceDetail.displayName
            RiskState   = $_.riskState
        }
    }
    if ($ExportPath) { $output | Export-Csv -Path $ExportPath -NoTypeInformation }
    return $output
}

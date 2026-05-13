function Get-GTStaleAccounts {
    <#
    .SYNOPSIS
        Finds user accounts that haven't signed in for N days.
    .DESCRIPTION
        Identifies stale accounts, flags licensed ones, and optionally exports to CSV.
    .PARAMETER DaysInactive
        Days since last sign-in (default: 90).
    .PARAMETER IncludeGuests
        Include guest accounts.
    .PARAMETER ExcludeServiceAccounts
        Exclude service accounts.
    .PARAMETER ExportPath
        Path to save CSV output.
    .EXAMPLE
        Get-GTStaleAccounts -DaysInactive 90 -ExportPath ./stale.csv
    #>
    [CmdletBinding()]
    [OutputType([PSCustomObject[]])]
    param(
        [int]$DaysInactive = 90,
        [switch]$IncludeGuests,
        [switch]$ExcludeServiceAccounts,
        [string]$ExportPath
    )
    $cutoff = (Get-Date).AddDays(-$DaysInactive).ToString("yyyy-MM-ddTHH:mm:ssZ")
    $filter = "signInActivity/lastSignInDateTime le $cutoff"
    if (-not $IncludeGuests) { $filter += " and userType eq 'Member'" }
    $uri = "https://graph.microsoft.com/beta/users?$filter=$filter&$select=displayName,userPrincipalName,signInActivity,createdDateTime,accountEnabled,assignedLicenses,userType"
    $results = Invoke-GraphRequest -Method GET -Uri $uri
    $output = $results | ForEach-Object {
        if ($ExcludeServiceAccounts -and $_.userPrincipalName -like '*svc*') { return }
        $lastSignIn = if ($_.signInActivity.lastSignInDateTime) { [datetime]::Parse($_.signInActivity.lastSignInDateTime) } else { $null }
        [PSCustomObject]@{
            DisplayName    = $_.displayName
            UPN            = $_.userPrincipalName
            LastSignIn     = $lastSignIn
            AccountType    = $_.userType
            CreatedDate    = $_.createdDateTime
            Licensed       = $_.assignedLicenses.Count -gt 0
        }
    }
    if ($ExportPath) { $output | Export-Csv -Path $ExportPath -NoTypeInformation }
    return $output
}

function Get-GTUser {
    <#
    .SYNOPSIS
        Gets user information from Azure AD.
    .DESCRIPTION
        Retrieves user details by UPN, ObjectId, or DisplayName.
    .PARAMETER Identity
        UPN, ObjectId, or DisplayName (supports wildcards).
    .PARAMETER All
        Return all users.
    .EXAMPLE
        Get-GTUser -Identity "john.doe@contoso.com"
    .EXAMPLE
        Get-GTUser -All
    #>
    [CmdletBinding()]
    [OutputType([PSCustomObject[]])]
    param(
        [string]$Identity,
        [switch]$All
    )
    if ($All) {
        $uri = "https://graph.microsoft.com/v1.0/users?$select=displayName,userPrincipalName,jobTitle,department,accountEnabled,createdDateTime,signInActivity,assignedLicenses"
        $results = Invoke-GraphRequest -Method GET -Uri $uri
    } elseif ($Identity) {
        $uri = "https://graph.microsoft.com/v1.0/users?$filter=startsWith(displayName,'$Identity') or startsWith(userPrincipalName,'$Identity')&$select=displayName,userPrincipalName,jobTitle,department,accountEnabled,createdDateTime,signInActivity,assignedLicenses"
        $results = Invoke-GraphRequest -Method GET -Uri $uri
    } else {
        throw "Specify -Identity or -All"
    }
    $results | ForEach-Object {
        $lastSignIn = if ($_.signInActivity.lastSignInDateTime) { [datetime]::Parse($_.signInActivity.lastSignInDateTime) } else { $null }
        [PSCustomObject]@{
            DisplayName      = $_.displayName
            UPN              = $_.userPrincipalName
            JobTitle         = $_.jobTitle
            Department       = $_.department
            AccountEnabled   = $_.accountEnabled
            LastSignIn       = $lastSignIn
            CreatedDateTime  = $_.createdDateTime
            AssignedLicenses = ($_.assignedLicenses.skuId | ForEach-Object { Convert-SkuIdToName $_ }) -join ", "
            MFAStatus        = "Unknown"
        }
    }
}

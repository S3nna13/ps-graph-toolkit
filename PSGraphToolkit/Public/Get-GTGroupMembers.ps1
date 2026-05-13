function Get-GTGroupMembers {
    <#
    .SYNOPSIS
        Gets members of an Azure AD group.
    .DESCRIPTION
        Returns user details for members of a specified group.
    .PARAMETER GroupName
        The display name of the group.
    .PARAMETER ObjectId
        The ObjectId of the group.
    .PARAMETER Recursive
        Include nested group members.
    .PARAMETER GroupType
        Filter by group type.
    .EXAMPLE
        Get-GTGroupMembers -GroupName "IT-Department"
    #>
    [CmdletBinding()]
    [OutputType([PSCustomObject[]])]
    param(
        [string]$GroupName,
        [string]$ObjectId,
        [switch]$Recursive,
        [ValidateSet('Security','M365','DynamicMembership')]
        [string]$GroupType
    )
    if ($GroupName) {
        $group = Invoke-GraphRequest -Method GET -Uri "https://graph.microsoft.com/v1.0/groups?\$filter=displayName eq '$GroupName'"
        $ObjectId = $group[0].id
    }
    if (-not $ObjectId) { throw "Specify -GroupName or -ObjectId" }
    $uri = "https://graph.microsoft.com/v1.0/groups/$ObjectId/members"
    $results = Invoke-GraphRequest -Method GET -Uri $uri
    $results | ForEach-Object {
        [PSCustomObject]@{
            DisplayName     = $_.displayName
            UPN             = $_.userPrincipalName
            Type            = $_.'@odata.type' -replace '#microsoft.graph.',''
            ObjectId        = $_.id
        }
    }
}

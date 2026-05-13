function Get-GTConditionalAccessPolicies {
    <#
    .SYNOPSIS
        Lists all Conditional Access policies with readable summaries.
    .DESCRIPTION
        Converts ObjectIds to display names and summarizes each policy.
    .PARAMETER EnabledOnly
        Show only enabled policies.
    .EXAMPLE
        Get-GTConditionalAccessPolicies -EnabledOnly
    #>
    [CmdletBinding()]
    [OutputType([PSCustomObject[]])]
    param([switch]$EnabledOnly)
    $uri = "https://graph.microsoft.com/v1.0/identity/conditionalAccess/policies"
    $results = Invoke-GraphRequest -Method GET -Uri $uri
    if ($EnabledOnly) { $results = $results | Where-Object { $_.state -eq 'enabled' } }
    $results | ForEach-Object {
        [PSCustomObject]@{
            Name           = $_.displayName
            State          = $_.state
            UsersIncluded  = ($_.conditions.users.includeUsers -join ', ')
            UsersExcluded  = ($_.conditions.users.excludeUsers -join ', ')
            AppsIncluded   = ($_.conditions.applications.includeApplications -join ', ')
            GrantControls  = ($_.grantControls.builtInControls -join ', ')
            Conditions     = ($_.conditions | ConvertTo-Json -Depth 3)
        }
    }
}

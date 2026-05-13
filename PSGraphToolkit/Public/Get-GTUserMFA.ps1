function Get-GTUserMFA {
    <#
    .SYNOPSIS
        Returns MFA registration status for users.
    .DESCRIPTION
        Checks MFA methods registered for each user and flags unprotected accounts.
    .PARAMETER Identity
        Specific user UPN. If omitted, checks all users.
    .PARAMETER UnregisteredOnly
        Filter to users with no MFA registered.
    .EXAMPLE
        Get-GTUserMFA
    .EXAMPLE
        Get-GTUserMFA -UnregisteredOnly
    #>
    [CmdletBinding()]
    [OutputType([PSCustomObject[]])]
    param(
        [string]$Identity,
        [switch]$UnregisteredOnly
    )
    $uri = "https://graph.microsoft.com/beta/users?$select=id,displayName,userPrincipalName,authenticationMethods"
    if ($Identity) {
        $uri += "&$filter=userPrincipalName eq '$Identity'"
    }
    $results = Invoke-GraphRequest -Method GET -Uri $uri
    $results | ForEach-Object {
        $methods = $_.authenticationMethods | ForEach-Object { $_.'@odata.type' }
        $mfaRegistered = $methods -contains '#microsoft.graph.microsoftAuthenticatorAuthenticationMethod' -or
                         $methods -contains '#microsoft.graph.phoneAuthenticationMethod' -or
                         $methods -contains '#microsoft.graph.fido2AuthenticationMethod'
        $obj = [PSCustomObject]@{
            DisplayName     = $_.displayName
            UPN             = $_.userPrincipalName
            MFARegistered   = $mfaRegistered
            Methods         = ($methods | ForEach-Object { $_ -replace '#microsoft.graph.','' -replace 'AuthenticationMethod','' }) -join ', '
        }
        if ($UnregisteredOnly -and $mfaRegistered) { return }
        $obj
    }
}

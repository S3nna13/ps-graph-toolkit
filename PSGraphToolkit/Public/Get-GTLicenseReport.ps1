function Get-GTLicenseReport {
    <#
    .SYNOPSIS
        Summarizes license allocation across the tenant.
    .DESCRIPTION
        Reports total, assigned, available, and wasted licenses per SKU.
    .PARAMETER Detailed
        List every user per license.
    .EXAMPLE
        Get-GTLicenseReport
    .EXAMPLE
        Get-GTLicenseReport -Detailed
    #>
    [CmdletBinding()]
    [OutputType([PSCustomObject[]])]
    param([switch]$Detailed)
    $uri = "https://graph.microsoft.com/v1.0/subscribedSkus"
    $results = Invoke-GraphRequest -Method GET -Uri $uri
    $output = $results | ForEach-Object {
        $friendly = $_.skuPartNumber
        $waste = ($_.prepaidUnits.enabled - $_.consumedUnits)
        [PSCustomObject]@{
            FriendlyName = $friendly
            Total        = $_.prepaidUnits.enabled
            Assigned     = $_.consumedUnits
            Available    = [math]::Max(0, $_.prepaidUnits.enabled - $_.consumedUnits)
            WasteCount   = [math]::Max(0, $waste)
        }
    }
    if ($Detailed) {
        $users = Invoke-GraphRequest -Method GET -Uri "https://graph.microsoft.com/v1.0/users?$select=displayName,userPrincipalName,assignedLicenses"
        $output = $users | ForEach-Object {
            $licenses = $_.assignedLicenses.skuId | ForEach-Object { Convert-SkuIdToName $_ }
            [PSCustomObject]@{
                User     = $_.userPrincipalName
                Licenses = ($licenses -join ', ')
            }
        }
    }
    return $output
}

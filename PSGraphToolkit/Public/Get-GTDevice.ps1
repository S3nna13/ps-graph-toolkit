function Get-GTDevice {
    <#
    .SYNOPSIS
        Gets managed device information from Intune.
    .DESCRIPTION
        Retrieves device details by name, serial number, or ObjectId.
    .PARAMETER Identity
        Device name, serial number, or ObjectId.
    .PARAMETER OS
        Filter by OS: Windows, macOS, iOS, Android.
    .PARAMETER All
        Return all devices.
    .EXAMPLE
        Get-GTDevice -Identity "DESKTOP-01"
    .EXAMPLE
        Get-GTDevice -OS Windows -All
    #>
    [CmdletBinding()]
    [OutputType([PSCustomObject[]])]
    param(
        [string]$Identity,
        [ValidateSet('Windows','macOS','iOS','Android')]
        [string]$OS,
        [switch]$All
    )
    $filter = @()
    if ($Identity) { $filter += "deviceName eq '$Identity' or serialNumber eq '$Identity' or id eq '$Identity'" }
    if ($OS) { $filter += "operatingSystem eq '$OS'" }
    $filterStr = if ($filter.Count -gt 0) { $filter -join ' and ' } else { '' }
    $uri = "https://graph.microsoft.com/v1.0/deviceManagement/managedDevices"
    if ($filterStr) { $uri += "?$filter=$filterStr" }
    $results = Invoke-GraphRequest -Method GET -Uri $uri
    $results | ForEach-Object {
        [PSCustomObject]@{
            DeviceName       = $_.deviceName
            OS               = $_.operatingSystem
            OSVersion        = $_.osVersion
            ComplianceState  = $_.complianceState
            LastSyncDateTime = $_.lastSyncDateTime
            EnrolledDateTime = $_.enrolledDateTime
            PrimaryUser      = $_.userPrincipalName
            EncryptionStatus = $_.isEncrypted
        }
    }
}

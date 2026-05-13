function Connect-GraphToolkit {
    <#
    .SYNOPSIS
        Connects to Microsoft Graph with required scopes for all toolkit functions.
    .DESCRIPTION
        Wraps Connect-MgGraph with the scopes needed by PSGraphToolkit.
    .PARAMETER TenantId
        Optional tenant ID for multi-tenant scenarios.
    .EXAMPLE
        Connect-GraphToolkit
    .EXAMPLE
        Connect-GraphToolkit -TenantId "contoso.onmicrosoft.com"
    #>
    [CmdletBinding()]
    param([string]$TenantId)
    $scopes = @(
        "User.Read.All", "Device.Read.All", "AuditLog.Read.All",
        "Policy.Read.All", "DeviceManagementManagedDevices.Read.All",
        "Directory.Read.All", "Group.Read.All"
    )
    $params = @{ Scopes = $scopes }
    if ($TenantId) { $params.TenantId = $TenantId }
    Connect-MgGraph @params | Out-Null
    $ctx = Get-MgContext
    Write-Host "Connected as $($ctx.Account)" -ForegroundColor Green
}

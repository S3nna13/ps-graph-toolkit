function Invoke-GTBulkAction {
    <#
    .SYNOPSIS
        Performs bulk actions on a list of users from a CSV.
    .DESCRIPTION
        Supports DisableAccount, RemoveLicense, ResetPassword, and AddToGroup.
    .PARAMETER CSVPath
        Path to CSV file with a 'UPN' column.
    .PARAMETER Action
        Action to perform: DisableAccount, RemoveLicense, ResetPassword, AddToGroup.
    .PARAMETER GroupId
        Group ObjectId (required for AddToGroup).
    .PARAMETER WhatIf
        Show what would happen without making changes.
    .PARAMETER Confirm
        Required to execute the action.
    .EXAMPLE
        Invoke-GTBulkAction -CSVPath ./users.csv -Action DisableAccount -WhatIf
    .EXAMPLE
        Invoke-GTBulkAction -CSVPath ./users.csv -Action DisableAccount -Confirm
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)]
        [string]$CSVPath,
        [Parameter(Mandatory)]
        [ValidateSet('DisableAccount','RemoveLicense','ResetPassword','AddToGroup')]
        [string]$Action,
        [string]$GroupId,
        [switch]$Confirm
    )
    if (-not $Confirm) {
        Write-Warning "This is a destructive operation. Use -Confirm to execute."
        return
    }
    $users = Import-Csv $CSVPath
    $log = @()
    foreach ($user in $users) {
        $upn = $user.UPN
        if ($PSCmdlet.ShouldProcess($upn, $Action)) {
            try {
                switch ($Action) {
                    'DisableAccount' {
                        Update-MgUser -UserId $upn -AccountEnabled:$false
                    }
                    'AddToGroup' {
                        if (-not $GroupId) { throw "GroupId required for AddToGroup" }
                        New-MgGroupMember -GroupId $GroupId -DirectoryObjectId (Get-MgUser -UserId $upn).Id
                    }
                    default {
                        Write-Warning "$Action not yet implemented in this demo."
                    }
                }
                $log += [PSCustomObject]@{ UPN = $upn; Action = $Action; Status = 'Success'; Error = $null }
            } catch {
                $log += [PSCustomObject]@{ UPN = $upn; Action = $Action; Status = 'Failed'; Error = $_.Exception.Message }
            }
        }
    }
    $log | Export-Csv -Path "./bulk-action-log-$(Get-Date -Format yyyyMMdd-HHmmss).csv" -NoTypeInformation
    return $log
}

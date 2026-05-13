@{
    RootModule           = 'PSGraphToolkit.psm1'
    ModuleVersion        = '1.0.0'
    GUID                 = 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'
    Author               = 'Christien Antonio'
    CompanyName          = ''
    Copyright            = '(c) 2026 Christien Antonio. All rights reserved.'
    Description          = 'Simplified wrapper functions for common Microsoft Graph API operations in enterprise IT administration.'
    PowerShellVersion    = '7.0'
    RequiredModules      = @('Microsoft.Graph.Authentication')
    FunctionsToExport    = @(
        'Connect-GraphToolkit',
        'Get-GTUser',
        'Get-GTUserMFA',
        'Get-GTDevice',
        'Get-GTDeviceCompliance',
        'Get-GTSignInLogs',
        'Get-GTGroupMembers',
        'Get-GTConditionalAccessPolicies',
        'Get-GTStaleAccounts',
        'Get-GTLicenseReport',
        'New-GTComplianceReport',
        'Invoke-GTBulkAction'
    )
    CmdletsToExport      = @()
    VariablesToExport    = @()
    AliasesToExport      = @()
    PrivateData          = @{
        PSData = @{
            Tags         = @('MicrosoftGraph', 'AzureAD', 'Intune', 'ITAdmin', 'Compliance', 'Audit')
            LicenseUri   = 'https://github.com/S3nna13/ps-graph-toolkit/blob/main/LICENSE'
            ProjectUri   = 'https://github.com/S3nna13/ps-graph-toolkit'
            ReleaseNotes = 'Initial release with core Graph toolkit functions.'
        }
    }
}

# PSGraphToolkit Usage Guide

## Installation

```powershell
# Clone the repository
git clone https://github.com/S3nna13/ps-graph-toolkit.git
cd ps-graph-toolkit

# Import the module
Import-Module ./PSGraphToolkit/PSGraphToolkit.psd1
```

## Quick Start

```powershell
# Connect to Microsoft Graph
Connect-GraphToolkit

# Get a user
Get-GTUser -Identity "john.doe@contoso.com"

# Run a compliance report
New-GTComplianceReport -OutputPath ./report.html
```

## Common Workflows

### Monthly Compliance Audit

```powershell
Connect-GraphToolkit
Get-GTDeviceCompliance -NonCompliantOnly -ExportPath ./noncompliant.csv
Get-GTUserMFA -UnregisteredOnly -ExportPath ./no-mfa.csv
Get-GTStaleAccounts -DaysInactive 90 -ExportPath ./stale.csv
New-GTComplianceReport -OutputPath ./monthly-report.html
```

### Stale Account Cleanup

```powershell
$stale = Get-GTStaleAccounts -DaysInactive 90 -ExcludeServiceAccounts
$stale | Export-Csv ./stale-accounts.csv -NoTypeInformation
# Review the CSV, then disable accounts
Invoke-GTBulkAction -CSVPath ./stale-accounts.csv -Action DisableAccount -WhatIf
```

### MFA Gap Analysis

```powershell
$mfa = Get-GTUserMFA -UnregisteredOnly
Write-Host "$($mfa.Count) users without MFA" -ForegroundColor Red
$mfa | Format-Table
```

## Full Function Reference

| Function | Description | Key Parameters |
|----------|-------------|----------------|
| `Connect-GraphToolkit` | Connect to Microsoft Graph | `-TenantId` |
| `Get-GTUser` | Get user details | `-Identity`, `-All` |
| `Get-GTUserMFA` | Check MFA status | `-UnregisteredOnly` |
| `Get-GTDevice` | Get managed devices | `-Identity`, `-OS`, `-All` |
| `Get-GTDeviceCompliance` | Compliance report | `-NonCompliantOnly`, `-ExportPath` |
| `Get-GTSignInLogs` | Query sign-in logs | `-DaysBack`, `-Status`, `-ExportPath` |
| `Get-GTGroupMembers` | Group membership | `-GroupName`, `-Recursive` |
| `Get-GTConditionalAccessPolicies` | List CA policies | `-EnabledOnly` |
| `Get-GTStaleAccounts` | Find inactive accounts | `-DaysInactive`, `-ExportPath` |
| `Get-GTLicenseReport` | License summary | `-Detailed` |
| `New-GTComplianceReport` | HTML dashboard | `-OutputPath` |
| `Invoke-GTBulkAction` | Bulk user actions | `-CSVPath`, `-Action`, `-Confirm` |

# ps-graph-toolkit

[![PowerShell](https://img.shields.io/badge/PowerShell-7+-blue.svg)](https://docs.microsoft.com/powershell/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Tests](https://github.com/S3nna13/ps-graph-toolkit/actions/workflows/test.yml/badge.svg)](https://github.com/S3nna13/ps-graph-toolkit/actions)

A collection of simplified wrapper functions for common Microsoft Graph API operations used in enterprise IT administration.

## Features

- Connect to Microsoft Graph with one command
- Query users, devices, sign-in logs, groups, and Conditional Access policies
- Generate compliance reports and license summaries
- Find stale accounts and MFA gaps
- Perform bulk actions with safety checks

## Installation

```powershell
git clone https://github.com/S3nna13/ps-graph-toolkit.git
cd ps-graph-toolkit
Import-Module ./PSGraphToolkit/PSGraphToolkit.psd1
```

## Quick Start

```powershell
# Connect to Graph
Connect-GraphToolkit

# Get a user
Get-GTUser -Identity "john.doe@contoso.com"

# Check device compliance
Get-GTDeviceCompliance -NonCompliantOnly

# Generate a compliance report
New-GTComplianceReport -OutputPath ./report.html
```

## Full Function Reference

| Function | Description |
|----------|-------------|
| `Connect-GraphToolkit` | Connect to Microsoft Graph with required scopes |
| `Get-GTUser` | Get user details by UPN, ID, or name |
| `Get-GTUserMFA` | Check MFA registration status |
| `Get-GTDevice` | Get managed device information |
| `Get-GTDeviceCompliance` | Compliance status summary |
| `Get-GTSignInLogs` | Query Azure AD sign-in logs |
| `Get-GTGroupMembers` | Get group members with details |
| `Get-GTConditionalAccessPolicies` | List CA policies |
| `Get-GTStaleAccounts` | Find inactive accounts |
| `Get-GTLicenseReport` | License utilization summary |
| `New-GTComplianceReport` | Generate HTML compliance dashboard |
| `Invoke-GTBulkAction` | Bulk user actions with safety checks |

## Requirements

- PowerShell 7+
- Microsoft.Graph.Authentication module
- Appropriate Azure AD permissions (see docs/USAGE.md)

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md)

## License

MIT License — see [LICENSE](LICENSE)

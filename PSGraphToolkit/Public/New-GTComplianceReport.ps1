function New-GTComplianceReport {
    <#
    .SYNOPSIS
        Generates an HTML compliance dashboard.
    .DESCRIPTION
        Combines device compliance, MFA coverage, stale accounts, and license data into a single HTML report.
    .PARAMETER OutputPath
        Path to save the HTML report (default: ./ComplianceReport.html).
    .EXAMPLE
        New-GTComplianceReport -OutputPath ./report.html
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([string]$OutputPath = './ComplianceReport.html')
    $devices = Get-GTDeviceCompliance
    $mfa = Get-GTUserMFA
    $stale = Get-GTStaleAccounts
    $licenses = Get-GTLicenseReport
    $html = @"
<!DOCTYPE html>
<html><head><meta charset='UTF-8'><title>Compliance Report</title>
<style>
body{font-family:Arial,sans-serif;margin:40px;background:#f5f5f5}
.header{background:#2c3e50;color:#fff;padding:20px;border-radius:8px}
.card{background:#fff;padding:20px;margin:15px 0;border-radius:8px;box-shadow:0 2px 4px rgba(0,0,0,0.1)}
.pass{color:green}.warn{color:orange}.fail{color:red}
table{width:100%;border-collapse:collapse;margin-top:10px}
th,td{padding:10px;text-align:left;border-bottom:1px solid #ddd}
th{background:#34495e;color:#fff}
</style></head><body>
<div class='header'><h1>Compliance Dashboard</h1><p>Generated: $(Get-Date)</p></div>
<div class='card'><h2>Device Compliance</h2><p>Total: $($devices.Count) | Compliant: $(($devices | Where-Object {$_.ComplianceState -eq 'compliant'}).Count)</p></div>
<div class='card'><h2>MFA Coverage</h2><p>Registered: $(($mfa | Where-Object {$_.MFARegistered}).Count) / $($mfa.Count)</p></div>
<div class='card'><h2>Stale Accounts (90d)</h2><p>$($stale.Count) accounts found</p></div>
<div class='card'><h2>License Utilization</h2><table><tr><th>SKU</th><th>Total</th><th>Assigned</th><th>Available</th></tr>
$(($licenses | ForEach-Object { "<tr><td>$($_.FriendlyName)</td><td>$($_.Total)</td><td>$($_.Assigned)</td><td>$($_.Available)</td></tr>" }) -join "`n")
</table></div>
</body></html>
"@
    $html | Out-File -FilePath $OutputPath -Encoding utf8
    Write-Host "Report saved to $OutputPath" -ForegroundColor Green
    return $OutputPath
}

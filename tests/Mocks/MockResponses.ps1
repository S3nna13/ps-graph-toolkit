$script:MockUser = [PSCustomObject]@{
    displayName = "John Doe"
    userPrincipalName = "john.doe@contoso.com"
    jobTitle = "IT Admin"
    department = "IT"
    accountEnabled = $true
    createdDateTime = "2024-01-01T00:00:00Z"
    signInActivity = @{ lastSignInDateTime = "2026-01-15T08:30:00Z" }
    assignedLicenses = @(@{ skuId = "6fd2c87f-b296-42f0-b197-1e91e994b900" })
}

$script:MockDevice = [PSCustomObject]@{
    deviceName = "DESKTOP-01"
    operatingSystem = "Windows"
    osVersion = "10.0.19045"
    complianceState = "compliant"
    lastSyncDateTime = "2026-01-20T10:00:00Z"
    enrolledDateTime = "2024-06-01T00:00:00Z"
    userPrincipalName = "john.doe@contoso.com"
    isEncrypted = $true
}

$script:MockSignIn = [PSCustomObject]@{
    createdDateTime = "2026-01-20T09:00:00Z"
    userPrincipalName = "john.doe@contoso.com"
    appDisplayName = "Office 365"
    status = @{ errorCode = 0 }
    ipAddress = "192.168.1.100"
    location = @{ city = "New York"; countryOrRegion = "US" }
    deviceDetail = @{ displayName = "DESKTOP-01" }
    riskState = "none"
}

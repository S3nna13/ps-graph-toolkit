BeforeAll {
    Import-Module "$PSScriptRoot/../PSGraphToolkit/PSGraphToolkit.psd1" -Force
    . "$PSScriptRoot/Mocks/MockResponses.ps1"
}

Describe "Get-GTUser" {
    It "Should return a user object with expected properties" {
        $result = Get-GTUser -Identity "john.doe@contoso.com"
        $result | Should -Not -BeNullOrEmpty
        $result.UPN | Should -Be "john.doe@contoso.com"
    }
}

Describe "Get-GTDevice" {
    It "Should return a device object with expected properties" {
        $result = Get-GTDevice -Identity "DESKTOP-01"
        $result | Should -Not -BeNullOrEmpty
        $result.DeviceName | Should -Be "DESKTOP-01"
    }
}

Describe "Get-GTSignInLogs" {
    It "Should return sign-in logs" {
        $result = Get-GTSignInLogs -DaysBack 7
        $result | Should -Not -BeNullOrEmpty
    }
}

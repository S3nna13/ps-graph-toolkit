function Invoke-GraphRequest {
    <#
    .SYNOPSIS
        Wraps Invoke-MgGraphRequest with retry logic and pagination.
    .DESCRIPTION
        Handles GET/POST/PATCH/DELETE requests to Microsoft Graph with automatic pagination,
        exponential backoff retry, and throttling respect.
    .PARAMETER Method
        HTTP method: GET, POST, PATCH, DELETE.
    .PARAMETER Uri
        The Graph API URI.
    .PARAMETER Body
        Optional request body for POST/PATCH.
    .PARAMETER MaxRetries
        Maximum retry attempts (default: 3).
    .OUTPUTS
        PSCustomObject[]
    #>
    [CmdletBinding()]
    [OutputType([PSCustomObject[]])]
    param(
        [Parameter(Mandatory)]
        [ValidateSet('GET','POST','PATCH','DELETE')]
        [string]$Method,
        [Parameter(Mandatory)]
        [string]$Uri,
        [object]$Body,
        [int]$MaxRetries = 3
    )
    $results = @()
    $attempt = 0
    $nextLink = $Uri
    do {
        $success = $false
        while (-not $success -and $attempt -lt $MaxRetries) {
            try {
                $response = Invoke-MgGraphRequest -Method $Method -Uri $nextLink -Body $Body -ErrorAction Stop
                $success = $true
                if ($response.value) {
                    $results += $response.value
                } elseif ($response -is [PSCustomObject]) {
                    $results += $response
                }
                $nextLink = $response.'@odata.nextLink'
            } catch {
                $statusCode = $_.Exception.Response.StatusCode.value__
                if ($statusCode -eq 429) {
                    $retryAfter = $_.Exception.Response.Headers.RetryAfter.Delta.TotalSeconds
                    if (-not $retryAfter) { $retryAfter = [math]::Pow(2, $attempt) }
                    Write-Warning "Throttled. Waiting $retryAfter seconds..."
                    Start-Sleep -Seconds $retryAfter
                    $attempt++
                } elseif ($statusCode -ge 500) {
                    $wait = [math]::Pow(2, $attempt)
                    Write-Warning "Server error $statusCode. Retrying in $wait seconds..."
                    Start-Sleep -Seconds $wait
                    $attempt++
                } else {
                    throw
                }
            }
        }
        if (-not $success) { throw "Request failed after $MaxRetries retries." }
    } while ($nextLink)
    return $results
}

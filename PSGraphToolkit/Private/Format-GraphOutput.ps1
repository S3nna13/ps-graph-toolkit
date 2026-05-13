function Format-GraphOutput {
    <#
    .SYNOPSIS
        Converts raw Graph response objects into clean, consistent PSCustomObjects.
    .DESCRIPTION
        Strips @odata metadata, converts datetime strings, and formats output.
    .PARAMETER InputObject
        The raw Graph response object(s).
    .PARAMETER OutputFormat
        Output format: Table (default), JSON, CSV.
    .OUTPUTS
        PSCustomObject[] or string
    #>
    [CmdletBinding()]
    [OutputType([PSCustomObject[]])]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [object[]]$InputObject,
        [ValidateSet('Table','JSON','CSV')]
        [string]$OutputFormat = 'Table'
    )
    process {
        $cleaned = foreach ($obj in $InputObject) {
            $hash = @{}
            foreach ($prop in $obj.PSObject.Properties) {
                if ($prop.Name -like '@odata*') { continue }
                $value = $prop.Value
                if ($value -is [string] -and $value -match '^\d{4}-\d{2}-\d{2}T') {
                    try { $value = [datetime]::Parse($value) } catch {}
                }
                $hash[$prop.Name] = $value
            }
            [PSCustomObject]$hash
        }
        switch ($OutputFormat) {
            'JSON' { $cleaned | ConvertTo-Json -Depth 10 }
            'CSV'  { $cleaned | ConvertTo-Csv -NoTypeInformation }
            default { $cleaned }
        }
    }
}

$csvFile = Join-Path $PSScriptRoot "resource-group.csv"
$outputFile = Join-Path $PSScriptRoot "terraform.tfvars"

if (-not (Test-Path $csvFile)) {
    Write-Error "CSV file not found: $csvFile"
    exit 1
}

function Convert-CsvToTfvars {
    param(
        [string]$InputPath,
        [string]$OutputPath
    )

    # Open with ReadWrite share so it works even while Excel has the file open
    $stream = [System.IO.File]::Open($InputPath, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
    try {
        $reader = New-Object System.IO.StreamReader($stream, [System.Text.Encoding]::UTF8)
        $rawContent = $reader.ReadToEnd()
    }
    finally {
        if ($reader) { $reader.Dispose() }
        if ($stream) { $stream.Dispose() }
    }

    $lines = $rawContent -split "\r?\n"
    $entries = @()
    $seen = @{}
    $isFirstDataLine = $true

    foreach ($line in $lines) {
        if ([string]::IsNullOrWhiteSpace($line)) { continue }

        $parts = $line.Split(",")
        if ($parts.Count -lt 2) {
            throw "Invalid row (expected 'rg,location'): $line"
        }

        $rg = $parts[0].Trim().Trim('"')
        $location = $parts[1].Trim().Trim('"')

        # Skip header row (e.g. "new,location" or "name,location" or "rg,location")
        if ($isFirstDataLine) {
            $isFirstDataLine = $false
            if ($location -ieq "location") { continue }
        }

        if (-not $rg -or -not $location) {
            throw "Incomplete row: $line"
        }

        if ($seen.ContainsKey($rg)) {
            throw "Duplicate resource group: $rg"
        }
        $seen[$rg] = $true

        # Escape HCL interpolation and quote values safely
        $rgEscaped = $rg.Replace('${', '$${').Replace('%{', '%%{')
        $locEscaped = $location.Replace('${', '$${').Replace('%{', '%%{')
        $rgJson = ConvertTo-Json -InputObject $rgEscaped -Compress
        $locJson = ConvertTo-Json -InputObject $locEscaped -Compress

        # Use clean unquoted key when it is a valid HCL identifier
        $key = if ($rg -match '^[a-zA-Z_][a-zA-Z0-9_-]*$') { $rg } else { $rgJson }

        $entries += "  $key = {`n    name     = $rgJson`n    location = $locJson`n  }"
    }

    $content = "rgs = {`n" + ($entries -join "`n") + "`n}`n"
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($OutputPath, $content, $utf8NoBom)
    return $content
}

$previousContent = ""
Write-Host "Monitoring '$csvFile' -> '$outputFile'. Press Ctrl+C to stop."

while ($true) {
    try {
        $lastWrite = (Get-Item $csvFile).LastWriteTimeUtc
        if ($lastWrite -ne $script:previousWrite -or $previousContent -eq "") {
            $newContent = Convert-CsvToTfvars -InputPath $csvFile -OutputPath $outputFile
            $script:previousWrite = $lastWrite
            if ($newContent -ne $previousContent) {
                $previousContent = $newContent
                Write-Host "[$(Get-Date -Format 'HH:mm:ss')] TFVARS updated: $outputFile"
            }
        }
    }
    catch {
        Write-Warning $_.Exception.Message
    }

    Start-Sleep -Seconds 2
}

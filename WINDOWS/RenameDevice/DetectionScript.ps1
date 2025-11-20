# Detection script for VSBWIN-<last5 of serial> naming standard

$Prefix = "CONWIN-"

try {
    $CurrentName = $env:COMPUTERNAME

    # Get BIOS serial number
    $bios = Get-CimInstance -ClassName Win32_BIOS -ErrorAction Stop
    $serial = $bios.SerialNumber

    if ([string]::IsNullOrWhiteSpace($serial)) {
        Write-Output "Serial number is empty or missing."
        exit 1
    }

    $serial = $serial.Trim()

    # Use last 5 characters (or full serial if shorter)
    if ($serial.Length -ge 5) {
        $Last5 = $serial.Substring($serial.Length - 5)
    } else {
        $Last5 = $serial
    }

    $ExpectedName = $Prefix + $Last5

    Write-Output "Current name:  $CurrentName"
    Write-Output "Expected name: $ExpectedName"

    if ($CurrentName -ieq $ExpectedName) {
        Write-Output "Device name matches required pattern. Detection = TRUE."
        exit 0   # App detected
    } else {
        Write-Output "Device name does NOT match required pattern. Detection = FALSE."
        exit 1   # App not detected
    }
}
catch {
    Write-Output "Detection script error: $($_.Exception.Message)"
    exit 1
}

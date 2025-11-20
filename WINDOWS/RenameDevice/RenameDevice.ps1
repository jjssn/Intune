# Prefix
$Prefix = "CONWIN-"

# Get current name
$CurrentName = $env:COMPUTERNAME

# Get serial number safely using CIM
$Serial = (Get-CimInstance -ClassName Win32_BIOS).SerialNumber

if (-not $Serial) {
    Write-Output "Failed to get serial number."
    exit 1
}

# Extract LAST 5 characters (or use whole string if shorter)
if ($Serial.Length -ge 5) {
    $Last5 = $Serial.Substring($Serial.Length - 5)
} else {
    $Last5 = $Serial
}

# Build new computer name
$NewName = $Prefix + $Last5
Write-Output "Current computer name: $CurrentName"
Write-Output "New computer name will be: $NewName"

# If name is already correct, no need to rename
if ($CurrentName -ieq $NewName) {
    Write-Output "Computer name already matches target. No change needed."

    # Optional: Ensure detection key exists
    # New-Item -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\ContosoIT" -Force | Out-Null
    # New-Item -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\ContosoIT\RenameComputer" -Force | Out-Null
    # New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\ContosoIT\RenameComputer" `
    #     -Name Version -Value "1.0" -PropertyType String -Force | Out-Null

    exit 0
}

# Rename WITHOUT immediate restart
Rename-Computer -NewName $NewName -Force

if ($LASTEXITCODE -ne 0 -and $LASTEXITCODE -ne $null) {
    Write-Output "Rename-Computer failed with exit code $LASTEXITCODE"
    exit $LASTEXITCODE
}

# Optional: detection registry key
# New-Item -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\ContosoIT" -Force | Out-Null
# New-Item -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\ContosoIT\RenameComputer" -Force | Out-Null
# New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\ContosoIT\RenameComputer" `
#     -Name Version -Value "1.0" -PropertyType String -Force | Out-Null

Write-Output "Rename scheduled. Reboot required to apply."

# 3010 = success, reboot required
exit 3010
#!/bin/bash

# Prefix for Mac devices
PREFIX="CONMAC-"

# Get current ComputerName (fallback to hostname if empty)
CURRENT_NAME=$(scutil --get ComputerName 2>/dev/null)
if [ -z "$CURRENT_NAME" ]; then
  CURRENT_NAME=$(hostname)
fi

echo "Current name: $CURRENT_NAME"

# Get serial number
SERIAL=$(system_profiler SPHardwareDataType 2>/dev/null | awk '/Serial Number/ {print $4}')

if [ -z "$SERIAL" ]; then
  echo "Could not retrieve serial number. Exiting."
  exit 1
fi

echo "Serial number: $SERIAL"

# Get last 5 characters of serial
LAST5=${SERIAL: -5}

# Build new name
NEW_NAME="${PREFIX}${LAST5}"
echo "Target name: $NEW_NAME"

# If already correct, do nothing
if [[ "$CURRENT_NAME" == "$NEW_NAME" ]]; then
  echo "Name already matches target. No changes needed."
  exit 0
fi

echo "Setting ComputerName, HostName and LocalHostName to: $NEW_NAME"

# Set all three names
scutil --set ComputerName "$NEW_NAME"
scutil --set HostName "$NEW_NAME"
scutil --set LocalHostName "$NEW_NAME"

# Optional: write a simple marker file for tracking (e.g. for Intune registry detection)
mkdir -p /Library/Contoso
echo "Renamed to $NEW_NAME on $(date)" > /Library/Contoso/device_rename.log

echo "Rename complete. A reboot or log out/in may be required for all changes to show everywhere."

exit 0

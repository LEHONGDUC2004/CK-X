#!/bin/bash
# Validate script for Question 5, Step 1: daemon.json enables live-restore and keeps the existing settings

F=/etc/docker/daemon.json
if [ ! -f "$F" ]; then
  echo "❌ $F does not exist"
  exit 1
fi

if ! jq -e . "$F" > /dev/null 2>&1; then
  echo "❌ $F is not valid JSON"
  cat "$F"
  exit 1
fi

if [ "$(jq -r '."live-restore"' "$F")" != "true" ]; then
  echo "❌ $F does not set \"live-restore\": true"
  cat "$F"
  exit 1
fi

# The settings that were already there must be kept (dockerd cannot run nested without vfs)
if [ "$(jq -r '."storage-driver"' "$F")" != "vfs" ]; then
  echo "❌ $F lost the existing \"storage-driver\": \"vfs\" setting"
  cat "$F"
  exit 1
fi

echo "✅ $F enables live-restore and keeps the existing settings"
exit 0

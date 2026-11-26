#!/bin/bash
# Validate script for Question 9, Step 1: Check if manifest file exists

F=/tmp/exam/q9/manifest.json

# Check if the manifest file exists
if [ ! -f "$F" ]; then
  echo "❌ Manifest file does not exist at $F"
  exit 1
fi

# `docker manifest inspect nginx:1.21.0` prints the multi-platform manifest list
# (it never names the image); with -v it prints an array of per-platform entries
if jq -e '(.manifests? // [] | map(.platform) | length > 0) or (type == "array" and (map(.Descriptor.platform) | length > 0))' "$F" > /dev/null 2>&1; then
  echo "✅ Manifest file holds the multi-platform manifest list"
  exit 0
fi

echo "❌ $F is not the manifest list of nginx:1.21.0 (expected the output of 'docker manifest inspect nginx:1.21.0')"
exit 1

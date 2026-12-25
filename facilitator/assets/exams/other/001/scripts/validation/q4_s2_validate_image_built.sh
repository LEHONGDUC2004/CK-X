#!/bin/bash
# Validate script for Question 4, Step 2: Check if image was built successfully

# Check if the image exists
entrypoints=$(docker image inspect -f '{{len .Config.Entrypoint}}' multi-stage:latest 2>/dev/null)

if [ "${entrypoints:-0}" -gt 0 ]; then
  echo "✅ Image 'multi-stage:latest' exists and has an entrypoint"
  exit 0
else
  echo "❌ Image 'multi-stage:latest' does not exist or has no ENTRYPOINT"
  exit 1
fi
 
#!/bin/bash
# Validate script for Question 15, Step 3: optimized image is much smaller than the original node:14 based one

if ! docker image inspect optimized-app:latest &> /dev/null; then
  echo "❌ Image 'optimized-app:latest' does not exist"
  exit 1
fi

# The original Dockerfile builds on node:14 (~900MB); a slim/alpine base with production deps stays far below 400MB
SIZE_MB=$(( $(docker image inspect optimized-app:latest --format '{{.Size}}') / 1024 / 1024 ))
if [ "$SIZE_MB" -ge 400 ]; then
  echo "❌ Image 'optimized-app:latest' is ${SIZE_MB}MB (expected below 400MB, the original node:14 image is ~900MB)"
  exit 1
fi

echo "✅ Image 'optimized-app:latest' is ${SIZE_MB}MB"
exit 0

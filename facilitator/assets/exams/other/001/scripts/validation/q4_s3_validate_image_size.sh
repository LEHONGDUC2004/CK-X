#!/bin/bash
# Validate script for Question 4, Step 3: Check if image size is optimized

docker image inspect multi-stage:latest &> /dev/null
if [ $? -ne 0 ]; then
  echo "❌ Image 'multi-stage:latest' does not exist"
  exit 1
fi

# a retagged base image is small too
if [ "$(docker image inspect -f '{{len .Config.Entrypoint}}' multi-stage:latest)" -eq 0 ]; then
  echo "❌ Image 'multi-stage:latest' has no ENTRYPOINT"
  exit 1
fi

# Size in bytes, compared with integer math (the jumphost has no bc)
image_size=$(docker image inspect multi-stage:latest --format='{{.Size}}')
image_size_mb=$(awk -v s="${image_size:-0}" 'BEGIN { printf "%.2f", s / 1048576 }')
if [ "${image_size:-0}" -lt $((20 * 1024 * 1024)) ]; then
  echo "✅ Image size is optimized: ${image_size_mb}MB (less than 20MB)"
  exit 0
else
  echo "❌ Image size is not optimized: ${image_size_mb}MB (expected: less than 20MB)"
  exit 1
fi

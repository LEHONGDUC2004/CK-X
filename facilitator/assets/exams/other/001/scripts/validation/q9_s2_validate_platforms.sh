#!/bin/bash
# Validate script for Question 9, Step 2: Check if platforms file exists with correct data

# Check if the platforms file exists
if [ ! -f /tmp/exam/q9/platforms.txt ]; then
  echo "❌ Platforms file does not exist at /tmp/exam/q9/platforms.txt"
  exit 1
fi

# Any format that names the architectures
if grep -Eq 'amd64|arm64' /tmp/exam/q9/platforms.txt; then
  echo "✅ Platforms file exists with valid content"
  exit 0
else
  echo "❌ Platforms file exists but does not list platforms such as linux/amd64 or linux/arm64"
  echo "Content:"
  cat /tmp/exam/q9/platforms.txt
  exit 1
fi
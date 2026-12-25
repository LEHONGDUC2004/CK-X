#!/bin/bash
# Validate script for Question 5, Step 1: Check if releases list is saved correctly

# Check if the releases file exists
if [ ! -f /tmp/exam/q5/releases.txt ]; then
  echo "❌ Releases list file does not exist at /tmp/exam/q5/releases.txt"
  exit 1
fi

# ops-agent lives in namespace ops-tools: only a list across all namespaces names it
if ! grep -q "ops-agent" /tmp/exam/q5/releases.txt; then
  echo "❌ Releases list does not include the releases of all namespaces"
  echo "File content:"
  cat /tmp/exam/q5/releases.txt
  exit 1
fi

echo "✅ Helm releases list is correctly saved"
echo "Sample content:"
head -5 /tmp/exam/q5/releases.txt
exit 0

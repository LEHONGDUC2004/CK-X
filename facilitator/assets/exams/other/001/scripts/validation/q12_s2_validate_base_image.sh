#!/bin/bash
# Validate script for Question 12, Step 2: Check if report contains correct base image information

# Check if the report file exists
if [ ! -f /tmp/exam/q12/image-report.txt ]; then
  echo "❌ Image report file does not exist at /tmp/exam/q12/image-report.txt"
  exit 1
fi

# webapp is built on node:14-alpine
if grep -Eiq 'alpine|node[^[:alnum:]]{0,3}v?14|NODE_VERSION[^0-9]{0,3}14' /tmp/exam/q12/image-report.txt; then
  echo "✅ Report contains base image information"
  exit 0
else
  echo "❌ Report does not name the base image (Node 14 on Alpine; see 'docker history webapp:latest')"
  exit 1
fi

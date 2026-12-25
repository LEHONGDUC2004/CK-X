#!/bin/bash
# Validate script for Question 12, Step 3: Check if report contains all required details

F=/tmp/exam/q12/image-report.txt
if [ ! -f "$F" ]; then
  echo "❌ Image report file does not exist at $F"
  exit 1
fi

layers=$(docker image inspect -f '{{len .RootFS.Layers}}' webapp:latest 2>/dev/null)
if [ -z "$layers" ]; then
  echo "❌ Image webapp:latest not found"
  exit 1
fi

missing=""
grep -i -A1 'layer' "$F" | grep -qw -- "$layers" || missing="$missing number-of-layers"
grep -qw '3000' "$F" || missing="$missing exposed-port"
grep -Eq 'NODE_ENV[^[:alnum:]]{1,6}production' "$F" || missing="$missing environment"
grep -Eq 'index\.js|docker-entrypoint\.sh' "$F" || missing="$missing entrypoint"

if [ -z "$missing" ]; then
  echo "✅ Report contains layers, port, environment and entrypoint of the image"
  exit 0
else
  echo "❌ Report is missing or has wrong values for:$missing"
  exit 1
fi

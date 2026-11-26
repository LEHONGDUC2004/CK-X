#!/bin/bash
# Validate script for Question 5, Step 2: the running Docker daemon has live restore enabled

LIVE=$(docker info --format '{{.LiveRestoreEnabled}}' 2>/dev/null)
if [ -z "$LIVE" ]; then
  echo "❌ The Docker daemon is not running (docker info failed)"
  exit 1
fi

if [ "$LIVE" != "true" ]; then
  echo "❌ The running Docker daemon does not have live restore enabled (reload it: kill -HUP \$(pidof dockerd))"
  exit 1
fi

echo "✅ The running Docker daemon has live restore enabled"
exit 0

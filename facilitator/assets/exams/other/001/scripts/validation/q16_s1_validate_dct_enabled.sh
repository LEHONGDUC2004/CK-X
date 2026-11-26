#!/bin/bash
# Validate script for Question 16, Step 1: Docker Content Trust is enabled in the documented commands

F=/tmp/exam/q16/dct-commands.sh
if [ ! -f "$F" ]; then
  echo "❌ Command file does not exist at $F"
  exit 1
fi

if ! grep -Eq '^[^#]*DOCKER_CONTENT_TRUST=["'\'']?1' "$F"; then
  echo "❌ $F does not enable Docker Content Trust (DOCKER_CONTENT_TRUST=1)"
  exit 1
fi

echo "✅ Docker Content Trust is enabled (DOCKER_CONTENT_TRUST=1)"
exit 0

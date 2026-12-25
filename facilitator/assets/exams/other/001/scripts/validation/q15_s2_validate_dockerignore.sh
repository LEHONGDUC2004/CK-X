#!/bin/bash
# Validate script for Question 15, Step 2: .dockerignore keeps dependencies and logs out of the build context

F=/tmp/exam/q15/.dockerignore
if [ ! -f "$F" ]; then
  echo "❌ .dockerignore does not exist at $F"
  exit 1
fi

if ! grep -Eq '^[[:space:]]*(\*\*/)?/?node_modules/?[[:space:]]*$' "$F"; then
  echo "❌ .dockerignore does not exclude node_modules"
  exit 1
fi

# a bare *.log only matches the context root, not logs/app.log
if ! grep -Eq '^[[:space:]]*((\*\*/)?/?logs(/?|/\*.*)|\*\*/\*\.log)[[:space:]]*$' "$F"; then
  echo "❌ .dockerignore does not exclude the log files (logs/ or **/*.log)"
  exit 1
fi

echo "✅ .dockerignore excludes node_modules and log files"
exit 0

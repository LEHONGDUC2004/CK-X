#!/bin/bash
# Validate script for Question 15, Step 1: Dockerfile layers ordered for caching and merged

F=/tmp/exam/q15/Dockerfile
if [ ! -f "$F" ]; then
  echo "❌ Dockerfile does not exist at $F"
  exit 1
fi

# Instructions only: comments and blank lines dropped, continuation lines joined
INSTR=$(sed -e 's/\r$//' "$F" | grep -v '^[[:space:]]*#' | sed -e ':a' -e '/\\$/N; s/\\\n//; ta' | grep -v '^[[:space:]]*$')

# Caching: package.json is copied before the rest of the code
PKG_LINE=$(echo "$INSTR" | grep -in '^[[:space:]]*COPY .*package' | head -1 | cut -d: -f1)
ALL_LINE=$(echo "$INSTR" | grep -in '^[[:space:]]*COPY[[:space:]]\+\.[[:space:]]\+[^[:space:]]\+[[:space:]]*$' | head -1 | cut -d: -f1)
if [ -z "$PKG_LINE" ]; then
  echo "❌ package.json is not copied on its own before the application code (no 'COPY package*.json ...')"
  exit 1
fi
if [ -n "$ALL_LINE" ] && [ "$PKG_LINE" -gt "$ALL_LINE" ]; then
  echo "❌ package.json is copied after 'COPY . .', so dependency layers are rebuilt on every code change"
  exit 1
fi

# Fewer layers: no two RUN or two ENV instructions in a row
DUP=$(echo "$INSTR" | awk '{k=toupper($1)} (k=="RUN"||k=="ENV") && k==p {print k; exit} {p=k}')
if [ -n "$DUP" ]; then
  echo "❌ Consecutive $DUP instructions found: merge them into one to reduce layers"
  exit 1
fi

echo "✅ Dockerfile copies package.json first and merges consecutive RUN/ENV instructions"
exit 0

#!/bin/bash
# Validate script for Question 7, Step 2: an upgrade of web-server set replicaCount=3
# (Question 11 rolls the release back to revision 1, so check the upgrade revisions, not the live Deployment)

if ! command -v helm &> /dev/null; then
  echo "❌ Helm command not found in PATH"
  exit 1
fi

for r in $(helm history web-server -n default -o json 2>/dev/null | jq -r '.[] | select(.revision > 1) | .revision'); do
  v=$(helm get values web-server -n default --revision "$r" -o json 2>/dev/null | jq -r '.replicaCount // empty')
  if [ "$v" = "3" ]; then
    echo "✅ Revision $r of release 'web-server' set replicaCount=3"
    exit 0
  fi
done

echo "❌ No upgrade of release 'web-server' set replicaCount=3"
helm history web-server -n default 2>&1
exit 1

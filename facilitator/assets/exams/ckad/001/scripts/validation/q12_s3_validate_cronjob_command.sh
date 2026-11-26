#!/bin/bash

CRONJOB_NAME="log-cleaner"
NAMESPACE="workloads"

# The command the task asks for
EXPECTED='find /var/log -type f -name "*.log" -mtime +7 -delete'

# What the container really runs: command + args together, as a JSON array
ACTUAL=$(kubectl get cronjob "$CRONJOB_NAME" -n "$NAMESPACE" -o json 2>/dev/null |
  jq -c '.spec.jobTemplate.spec.template.spec.containers[0] | (.command // []) + (.args // [])')

# Accept it run through a shell (sh -c "<command>", split over command/args or not)
# or run directly (find /var/log ... with each word as its own item)
if jq -e --arg cmd "$EXPECTED" '
     . == ["/bin/sh", "-c", $cmd] or . == ["sh", "-c", $cmd]
     or . == ($cmd | split(" ") | map(gsub("\""; "")))' <<< "${ACTUAL:-null}" > /dev/null; then
    echo "✅ Success: CronJob '$CRONJOB_NAME' runs the correct command"
    exit 0
else
    echo "❌ Error: CronJob '$CRONJOB_NAME' does not run the correct command"
    echo "Expected: $EXPECTED (directly, or via sh -c)"
    echo "Actual command + args: ${ACTUAL:-none}"
    exit 1
fi

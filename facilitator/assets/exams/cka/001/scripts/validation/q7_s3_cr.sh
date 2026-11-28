#!/bin/bash
. "$(dirname "$0")/_lib.sh"
a=$(kubectl get agents.monitoring.example.com node-agent -n monitoring -o json 2>/dev/null) || fail "Agent node-agent not found in namespace monitoring"
jq -e '.spec.interval=="30s"' <<<"$a" >/dev/null || fail "Agent node-agent has spec $(jq -c .spec <<<"$a")"

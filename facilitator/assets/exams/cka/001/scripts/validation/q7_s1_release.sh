#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(helm list -n monitoring -o json 2>/dev/null | jq -c '.[] | select(.name=="agent")')
[[ -n $s ]] || fail "release agent not found in namespace monitoring"
jq -e '.status=="deployed" and .chart=="agent-0.1.0"' <<<"$s" >/dev/null || fail "release agent is $(jq -r '"\(.chart) \(.status)"' <<<"$s")"
v=$(helm get values agent -n monitoring --all -o json 2>/dev/null)
jq -e '.replicaCount==2 and .config.level=="debug"' <<<"$v" >/dev/null || fail "release agent has replicaCount $(jq -r .replicaCount <<<"$v") and config.level $(jq -r .config.level <<<"$v")"

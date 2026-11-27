#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy checkout -n checkout -o json 2>/dev/null) || fail "Deployment checkout not found in namespace checkout"
s=$(jq -r --arg p readinessProbe -f "$(dirname "$0")/q9_probe.jq" <<<"$d")
IFS='|' read -r kind path port delay period <<<"$s"
[[ $kind == http && $path == / && $port == 80 && $period == 5 ]] || fail "readinessProbe kind|path|port|delay|period = $s (expected: http|/|80|*|5)"

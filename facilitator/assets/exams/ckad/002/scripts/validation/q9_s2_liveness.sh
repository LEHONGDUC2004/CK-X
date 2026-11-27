#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy checkout -n checkout -o json 2>/dev/null) || fail "Deployment checkout not found in namespace checkout"
s=$(jq -r --arg p livenessProbe -f "$(dirname "$0")/q9_probe.jq" <<<"$d")
[[ $s == 'tcp||80|10|15' ]] || fail "livenessProbe kind|path|port|delay|period = $s (expected: tcp||80|10|15)"

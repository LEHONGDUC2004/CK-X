#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get deploy heartbeat -n hardened -o json 2>/dev/null | jq -c -f "$(dirname "$0")/q14_sc.jq") || fail "Deployment heartbeat not found in namespace hardened"
[[ -n $s ]] || fail "No container heartbeat"
jq -e '.rofs==true and .user==1000 and .nonroot==true' <<<"$s" >/dev/null || fail "heartbeat needs readOnlyRootFilesystem, runAsUser 1000 and runAsNonRoot (effective: $s)"

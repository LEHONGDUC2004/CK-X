#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get deploy heartbeat -n hardened -o json 2>/dev/null | jq -r -f "$(dirname "$0")/q14_sc.jq" | jq -r .seccomp) || fail "Deployment heartbeat not found in namespace hardened"
[[ $s == RuntimeDefault ]] || fail "heartbeat seccompProfile is '$s' (expected: RuntimeDefault)"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
p=$(kubectl get pod vault-agent -n debugging -o json 2>/dev/null) || fail "Pod vault-agent not found in namespace debugging"
t=$(jq -r '[.spec.ephemeralContainers[]? | select(.name=="debugger") | .targetContainerName // "none"][0] // empty' <<<"$p")
[[ -n $t ]] || fail "Pod vault-agent has no ephemeral container debugger"
[[ $t == app ]] || fail "ephemeral container debugger targets '$t' (expected container app, so it sees its processes)"

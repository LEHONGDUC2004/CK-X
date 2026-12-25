#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy vault-agent -n vault -o json 2>/dev/null) || fail "Deployment vault-agent not found in namespace vault"
s=$(jq -c -f "$(dirname "$0")/q13_sc.jq" <<<"$d")
[[ -n $s ]] || fail "No container named agent"
jq -e '(.runAsUser == 1000 and .runAsNonRoot == true)' <<<"$s" >/dev/null || fail "Container agent is missing: runAsUser 1000 and runAsNonRoot true (effective: $s)"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy vault-agent -n vault >/dev/null 2>&1 || fail "Deployment vault-agent not found in namespace vault"
rollout_ok vault-agent vault || fail "Deployment vault-agent rollout is not complete"
p=$(live_pods vault-agent vault | head -1)
u=$(kubectl exec "$p" -n vault -c agent -- id -u 2>/dev/null)
[[ $u == 1000 ]] || fail "Container agent runs as uid '$u' (expected: 1000)"

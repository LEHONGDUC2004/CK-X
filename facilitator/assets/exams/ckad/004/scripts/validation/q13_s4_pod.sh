#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy deployer -n apps -o json 2>/dev/null) || fail "Deployment deployer not found in namespace apps"
jq -e '.spec.template.spec.serviceAccountName=="deployer"' <<<"$d" >/dev/null || fail "Deployment deployer runs as ServiceAccount $(jq -r '.spec.template.spec.serviceAccountName // "default"' <<<"$d") (expected deployer)"
rollout_ok deployer apps || fail "Deployment deployer is not fully rolled out"
p=$(live_pods deployer apps | head -1)
for _ in $(seq 1 10); do kubectl logs "$p" -n apps --tail=1 2>/dev/null | grep -q '^OK' && exit 0; sleep 3; done
fail "Pod $p logs: '$(kubectl logs "$p" -n apps --tail=1 2>/dev/null)' (expected OK)"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy worker -n tokens -o json 2>/dev/null) || fail "Deployment worker not found in namespace tokens"
jq -e '(.spec.template.spec.serviceAccountName // "default")=="restricted"' <<<"$d" >/dev/null || fail "worker does not run as ServiceAccount restricted"
rollout_ok worker tokens || fail "Deployment worker is not fully rolled out"
p=$(live_pods worker tokens | head -1)
kubectl exec "$p" -n tokens -- test -e /var/run/secrets/kubernetes.io/serviceaccount/token 2>/dev/null && fail "Pod $p of worker still has a token"
exit 0

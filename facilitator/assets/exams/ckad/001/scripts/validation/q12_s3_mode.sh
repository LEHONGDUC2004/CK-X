#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy portal -n portal >/dev/null 2>&1 || fail "Deployment portal not found in namespace portal"
rollout_ok portal portal || fail "Deployment portal rollout is not complete"
m=$(kubectl exec "$(live_pods portal portal | head -1)" -n portal -- stat -L -c %a /etc/portal/secrets/token 2>/dev/null)
[[ $m == 400 ]] || fail "/etc/portal/secrets/token has mode '${m:-missing}' (expected: 0400)"

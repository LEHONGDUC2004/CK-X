#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy portal -n portal >/dev/null 2>&1 || fail "Deployment portal not found in namespace portal"
rollout_ok portal portal || fail "Deployment portal rollout is not complete"
p=$(live_pods portal portal | head -1)
[[ $(kubectl exec "$p" -n portal -- cat /etc/portal/config/settings.json 2>/dev/null) == '{"theme":"dark","items":20}' ]] || fail "/etc/portal/config/settings.json is missing or wrong in the Pod"
[[ $(kubectl exec "$p" -n portal -- cat /etc/portal/secrets/token 2>/dev/null) == pt-7f3a91 ]] || fail "/etc/portal/secrets/token is missing or wrong in the Pod"

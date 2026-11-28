#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy gateway -n gateway -o json 2>/dev/null) || fail "Deployment gateway not found in namespace gateway"
jq -e 'any(.spec.template.spec.containers[] | select(.name=="nginx") | .envFrom[]?; .secretRef.name=="gateway-env")' <<<"$d" >/dev/null || fail "container nginx has no envFrom secretRef gateway-env"
rollout_ok gateway gateway || fail "Deployment gateway is not fully rolled out"
p=$(live_pods gateway gateway | head -1)
e=$(kubectl exec "$p" -n gateway -c nginx -- printenv APP_ENV API_TOKEN 2>/dev/null | tr '\n' ' ')
[[ $e == "production tok-8812 " ]] || fail "Pod $p has APP_ENV/API_TOKEN = '$e' (expected production tok-8812)"

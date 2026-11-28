#!/bin/bash
. "$(dirname "$0")/_lib.sh"
. "$(dirname "$0")/q8_lib.sh"
kubectl get httproutes.gateway.networking.k8s.io app-route -n web8 >/dev/null 2>&1 || fail "HTTPRoute app-route not found in namespace web8"
b=$(rule /)
read -r w1 w2 < <(sed -E 's/app-v1:80:([0-9]+) app-v2:80:([0-9]+)/\1 \2/' <<<"$b")
[[ $b =~ ^app-v1:80:[0-9]+\ app-v2:80:[0-9]+$ && $w1 -gt 0 && $((w1)) -eq $((4*w2)) ]] || fail "path / sends to '$b' (expected app-v1:80 and app-v2:80 weighted 80/20)"

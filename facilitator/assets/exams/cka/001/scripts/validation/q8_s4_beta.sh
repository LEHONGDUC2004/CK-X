#!/bin/bash
. "$(dirname "$0")/_lib.sh"
. "$(dirname "$0")/q8_lib.sh"
kubectl get httproutes.gateway.networking.k8s.io app-route -n web8 >/dev/null 2>&1 || fail "HTTPRoute app-route not found in namespace web8"
b=$(rule /beta)
[[ $b =~ ^app-v2:80:[0-9]+$ ]] || fail "path /beta sends to '$b' (expected only app-v2:80)"

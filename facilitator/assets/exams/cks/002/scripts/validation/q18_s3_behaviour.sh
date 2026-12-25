#!/bin/bash
. "$(dirname "$0")/_lib.sh"
wait_api || fail "API server not ready"
kubectl -n default delete pod ipw-probe-latest ipw-probe-tagged --now --ignore-not-found >/dev/null 2>&1
o=$(kubectl -n default run ipw-probe-latest --image=nginx:latest 2>&1)
if echo "$o" | grep -q "created"; then kubectl -n default delete pod ipw-probe-latest --now >/dev/null 2>&1; fail "nginx:latest was admitted"; fi
echo "$o" | grep -qi 'image policy webhook' || fail "not rejected by ImagePolicyWebhook: $o"
kubectl -n default run ipw-probe-tagged --image=nginx:1.27-alpine >/dev/null 2>&1 || fail "image with an explicit tag was rejected"
kubectl -n default delete pod ipw-probe-tagged --now >/dev/null 2>&1
ok "latest denied, tagged allowed"

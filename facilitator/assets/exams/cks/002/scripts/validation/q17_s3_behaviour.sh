#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
for i in $(seq 1 40); do kubectl get --raw /readyz >/dev/null 2>&1 && break; sleep 3; done
kubectl -n default delete pod ipw-probe-latest ipw-probe-tagged --now >/dev/null 2>&1
o=$(kubectl -n default run ipw-probe-latest --image=nginx:latest 2>&1)
if echo "$o" | grep -q created; then kubectl -n default delete pod ipw-probe-latest --now >/dev/null 2>&1; fail "nginx:latest was admitted"; fi
echo "$o" | grep -qi 'image policy webhook' || fail "not rejected by ImagePolicyWebhook: $o"
kubectl -n default run ipw-probe-tagged --image=nginx:1.27-alpine >/dev/null 2>&1 || fail "tagged image rejected"
kubectl -n default delete pod ipw-probe-tagged --now >/dev/null 2>&1
ok "latest denied, tagged allowed"

#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
for i in $(seq 1 12); do
  c=$(curl -sk -o /dev/null -w '%{http_code}' https://k8s-api-server:6444/api/v1/namespaces)
  [ "$c" = "401" ] && break; sleep 5
done
[ "$c" = "401" ] || fail "anonymous request returned HTTP $c"
kubectl get ns >/dev/null 2>&1 && ok "anonymous 401, admin ok" || fail "admin kubectl broken"

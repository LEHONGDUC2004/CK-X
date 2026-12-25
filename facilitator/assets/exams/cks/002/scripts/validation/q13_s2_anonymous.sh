#!/bin/bash
. "$(dirname "$0")/_lib.sh"
wait_api || fail "API server not ready"
for i in $(seq 1 12); do
  c=$(curl -sk -o /dev/null -w '%{http_code}' https://k8s-api-server:6444/api/v1/namespaces)
  [ "$c" = "401" ] && break; sleep 5
done
[ "$c" = "401" ] || fail "anonymous request returned HTTP $c (expected 401)"
kubectl get ns >/dev/null 2>&1 && ok "anonymous 401, admin kubectl works" || fail "admin kubectl broken"

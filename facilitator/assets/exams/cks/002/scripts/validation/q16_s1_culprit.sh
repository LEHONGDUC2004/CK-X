#!/bin/bash
. "$(dirname "$0")/_lib.sh"
wait_api || fail "API server not ready"
r=$(kubectl -n apps get deploy cache-warmer -o jsonpath='{.spec.replicas}' 2>/dev/null)
[ "$r" = "0" ] || fail "cache-warmer replicas=${r:-missing}"
for i in $(seq 1 12); do
  n=$(kubectl -n apps get pods -l app=cache-warmer --no-headers 2>/dev/null | wc -l | tr -d ' ')
  [ "$n" = "0" ] && ok "cache-warmer scaled to 0, no Pods left"
  sleep 5
done
fail "cache-warmer Pods still exist"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
wait_api || fail "API server not ready"
[ "$(kubectl -n apps get deploy cache-warmer -o jsonpath='{.spec.replicas}' 2>/dev/null)" = "0" ] || fail "culprit not handled yet"
for d in metrics-agent log-shipper; do
  rollout_ok $d apps || fail "$d is not running with its original 1 replica"
  [ "$(kubectl -n apps get deploy $d -o jsonpath='{.spec.replicas}')" = "1" ] || fail "$d replicas changed"
done
ok "other Deployments untouched and running"

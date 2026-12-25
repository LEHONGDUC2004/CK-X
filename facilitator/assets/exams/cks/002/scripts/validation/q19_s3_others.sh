#!/bin/bash
. "$(dirname "$0")/_lib.sh"
[ "$(kubectl -n batch-jobs get deploy report-gen -o jsonpath='{.spec.replicas}' 2>/dev/null)" = "0" ] || fail "culprit not handled yet"
for d in cache-sync queue-worker; do
  rollout_ok $d batch-jobs || fail "$d is not running"
  [ "$(kubectl -n batch-jobs get deploy $d -o jsonpath='{.spec.replicas}')" = "1" ] || fail "$d replicas changed"
done
node-exec cluster3-worker 'ss -ltn | grep -q ":6667 "' || fail "the listener of cache-sync (6667) is gone"
ok "other Deployments untouched"

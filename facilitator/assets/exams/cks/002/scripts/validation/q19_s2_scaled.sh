#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(kubectl -n batch-jobs get deploy report-gen -o jsonpath='{.spec.replicas}' 2>/dev/null)
[ "$r" = "0" ] || fail "report-gen replicas=${r:-missing}"
for i in $(seq 1 12); do
  node-exec cluster3-worker 'ss -ltn | grep -q ":6666 "' || ok "report-gen scaled to 0, nothing listens on 6666 any more"
  sleep 5
done
fail "something still listens on TCP 6666 on cluster3-worker"

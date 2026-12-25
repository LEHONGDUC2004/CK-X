#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(kubectl -n apps get deploy inventory-sync -o jsonpath='{.spec.replicas}' 2>/dev/null)
[[ $r == 0 ]] || fail "inventory-sync replicas=$r"
for d in cache-refresh metrics-pusher; do
  s=$(kubectl -n apps get deploy $d -o jsonpath='{.spec.replicas} {.status.readyReplicas}' 2>/dev/null)
  [[ $s == "1 1" ]] || fail "$d was changed (replicas/ready: $s)"
done
exit 0

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for i in $(seq 1 20); do
  r=$(kubectl -n restricted-ns get deploy pss-app -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
  [ "${r:-0}" = "2" ] && ok "2/2 replicas ready"
  sleep 5
done
fail "ready replicas: ${r:-0}"

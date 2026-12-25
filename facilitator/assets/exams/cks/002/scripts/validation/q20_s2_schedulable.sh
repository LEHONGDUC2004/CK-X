#!/bin/bash
. "$(dirname "$0")/_lib.sh"
node-exec cluster3-worker '[ -f /var/lib/ckx/q20-downgraded ]' || fail "setup never downgraded cluster3-worker (download failed?) - restart the exam"
[ "$(kubectl get node cluster3-worker -o jsonpath='{.status.nodeInfo.kubeletVersion}')" = "v1.37.0" ] || fail "worker not upgraded yet"
for i in $(seq 1 12); do
  u=$(kubectl get node cluster3-worker -o jsonpath='{.spec.unschedulable}')
  s=$(kubectl get node cluster3-worker -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}')
  [ "$u" != "true" ] && [ "$s" = "True" ] && break; sleep 5
done
cp=$(kubectl get node cluster3-control-plane -o jsonpath='{.status.nodeInfo.kubeletVersion}')
[ "$u" != "true" ] && [ "$s" = "True" ] && [ "$cp" = "v1.37.0" ] && ok "Ready, schedulable, control plane untouched" || fail "unschedulable=$u ready=$s control-plane=$cp"

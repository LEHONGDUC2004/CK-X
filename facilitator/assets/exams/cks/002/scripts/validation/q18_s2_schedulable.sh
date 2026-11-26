#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
node-exec cluster3-worker '[ -f /var/lib/ckx/q18-downgraded ]' || fail "setup never downgraded cluster3-worker (download failed?) - restart the exam"
[ "$(kubectl get node cluster3-worker -o jsonpath='{.status.nodeInfo.kubeletVersion}')" = "v1.35.8" ] || fail "worker not upgraded yet"
u=$(kubectl get node cluster3-worker -o jsonpath='{.spec.unschedulable}')
s=$(kubectl get node cluster3-worker -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}')
cp=$(kubectl get node cluster3-control-plane -o jsonpath='{.status.nodeInfo.kubeletVersion}')
[ "$u" != "true" ] && [ "$s" = "True" ] && [ "$cp" = "v1.35.8" ] && ok "Ready, schedulable" || fail "unschedulable=$u ready=$s control-plane=$cp"

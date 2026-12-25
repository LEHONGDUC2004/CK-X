#!/bin/bash
. "$(dirname "$0")/_q15.sh"
kubectl -n payments delete deploy ckx-bad ckx-good --ignore-not-found >/dev/null 2>&1
kubectl -n payments create deployment ckx-bad --image=quay.io/prometheus/busybox:latest >/dev/null 2>&1 || fail "cannot create probe Deployment"
kubectl -n payments create deployment ckx-good --image=registry.k8s.io/pause:3.10 >/dev/null 2>&1
res=fail
for i in $(seq 1 25); do
  g=$(kubectl -n payments get deploy ckx-good -o jsonpath='{.status.availableReplicas}' 2>/dev/null)
  rf=$(kubectl -n payments get rs -l app=ckx-bad -o json 2>/dev/null | jq '[.items[].status.conditions[]? | select(.type=="ReplicaFailure" and .status=="True")] | length')
  np=$(kubectl -n payments get pods -l app=ckx-bad --no-headers 2>/dev/null | wc -l)
  if [[ ${g:-0} -ge 1 && ${rf:-0} -ge 1 && $np -eq 0 ]]; then res=ok; break; fi
  sleep 3
done
kubectl -n payments delete deploy ckx-bad ckx-good --ignore-not-found --wait=false >/dev/null 2>&1
[[ $res == ok ]] || fail "Deployment with a disallowed image still gets Pods (or the allowed one does not run): good=$g replicaFailure=$rf badPods=$np"
exit 0

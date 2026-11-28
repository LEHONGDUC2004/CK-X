#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy frontend -n spread >/dev/null 2>&1 || fail "Deployment frontend not found in namespace spread"
bash "$(dirname "$0")/q2_s1_spec.sh" >/dev/null 2>&1 || fail "frontend has no hostname spread constraint yet"
[[ $(kubectl get deploy frontend -n spread -o jsonpath='{.spec.replicas}') == 4 ]] || fail "frontend must keep 4 replicas"
rollout_ok frontend spread || fail "not all 4 Pods of frontend run"
d=$(for p in $(live_pods frontend spread); do kubectl get pod $p -n spread -o jsonpath='{.spec.nodeName}{"\n"}'; done | sort | uniq -c | awk '{print $2"="$1}' | tr '\n' ' ')
[[ $d == "cluster1-worker=2 cluster1-worker2=2 " ]] || fail "Pods per node: $d (expected 2 on each worker)"

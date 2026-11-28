#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy analytics -n analytics12 >/dev/null 2>&1 || fail "Deployment analytics not found"
rollout_ok analytics analytics12 || fail "Deployment analytics does not run"
p=$(live_pods analytics analytics12 | head -1)
[[ $(kubectl get pod $p -n analytics12 -o jsonpath='{.spec.nodeName}') == cluster2-worker ]] || fail "Pod $p does not run on cluster2-worker"

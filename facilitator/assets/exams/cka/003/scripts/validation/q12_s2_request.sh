#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy analytics -n analytics12 >/dev/null 2>&1 || fail "Deployment analytics not found"
rollout_ok analytics analytics12 || fail "the analytics Pod is not scheduled and running"
p=$(live_pods analytics analytics12 | head -1)
c=$(kubectl get pod $p -n analytics12 -o jsonpath='{.spec.containers[0].resources.requests.cpu}')
[[ -n $c && $c != 0 ]] || fail "analytics has no CPU request"

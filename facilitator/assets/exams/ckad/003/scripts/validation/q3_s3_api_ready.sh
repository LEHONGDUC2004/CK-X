#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy api -n orders >/dev/null 2>&1 || fail "Deployment api not found in namespace orders"
rollout_ok api orders || fail "Deployment api is not ready"
p=$(live_pods api orders | head -1)
[[ $(kubectl get pod "$p" -n orders -o jsonpath='{.status.containerStatuses[0].restartCount}') == 0 ]] || fail "The api Pod restarted (it must wait for db instead of crashing)"

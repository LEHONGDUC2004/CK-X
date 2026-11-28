#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy app -n sidecar >/dev/null 2>&1 || fail "Deployment app not found in namespace sidecar"
rollout_ok app sidecar || fail "Deployment app is not fully rolled out"
p=$(live_pods app sidecar | head -1)
pod_ready "$p" sidecar || fail "Pod $p is not ready"
s=$(kubectl get pod "$p" -n sidecar -o json | jq -r '.status.containerStatuses[] | select(.name=="main") | .restartCount')
[[ $s == 0 ]] || fail "container main of Pod $p restarted $s times"
kubectl logs "$p" -n sidecar -c main 2>/dev/null | grep -q 'loaded mode=fast' || fail "container main did not load its config from proxy"

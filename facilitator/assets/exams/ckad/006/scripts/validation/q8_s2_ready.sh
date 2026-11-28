#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy api -n probes6 >/dev/null 2>&1 || fail "Deployment api not found in namespace probes6"
jq -e '.spec.template.spec.containers[0].readinessProbe' <(kubectl get deploy api -n probes6 -o json) >/dev/null || fail "container api has no readiness probe"
rollout_ok api probes6 || fail "Deployment api is not fully rolled out"
for p in $(live_pods api probes6); do
    s=$(kubectl get pod "$p" -n probes6 -o jsonpath='{.status.containerStatuses[0].ready} {.status.containerStatuses[0].restartCount}')
    [[ $s == "true 0" ]] || fail "Pod $p is not ready without restarts ($s)"
done

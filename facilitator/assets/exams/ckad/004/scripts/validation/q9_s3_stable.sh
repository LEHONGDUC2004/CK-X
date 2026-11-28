#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy pinger -n pinger >/dev/null 2>&1 || fail "Deployment pinger not found in namespace pinger"
rollout_ok pinger pinger || fail "Deployment pinger is not fully rolled out"
# judge each Pod once it is 40s old: by then the broken probe has restarted it at least once
for _ in $(seq 1 20); do
    young=0; now=$(date +%s)
    for p in $(live_pods pinger pinger); do
        t=$(kubectl get pod "$p" -n pinger -o jsonpath='{.status.startTime}')
        [[ $(( now - $(date -d "$t" +%s) )) -lt 40 ]] && young=1
    done
    [[ $young == 0 ]] && break; sleep 5
done
for p in $(live_pods pinger pinger); do
    s=$(kubectl get pod "$p" -n pinger -o json | jq -r '[.status.containerStatuses[]? | select(.name=="app") | "\(.ready) \(.restartCount)"][0]')
    [[ $s == "true 0" ]] || fail "Pod $p is not stable (ready restarts = $s)"
done

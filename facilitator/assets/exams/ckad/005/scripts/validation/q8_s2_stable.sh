#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy slowapi -n slowapi >/dev/null 2>&1 || fail "Deployment slowapi not found in namespace slowapi"
rollout_ok slowapi slowapi || fail "Deployment slowapi is not fully rolled out"
for _ in $(seq 1 30); do
    young=0; now=$(date +%s)
    for p in $(live_pods slowapi slowapi); do
        t=$(kubectl get pod "$p" -n slowapi -o jsonpath='{.status.startTime}')
        [[ $(( now - $(date -d "$t" +%s) )) -lt 60 ]] && young=1
    done
    [[ $young == 0 ]] && break; sleep 5
done
for p in $(live_pods slowapi slowapi); do
    s=$(kubectl get pod "$p" -n slowapi -o jsonpath='{.status.containerStatuses[0].restartCount}')
    [[ $s == 0 ]] || fail "Pod $p restarted $s times"
done

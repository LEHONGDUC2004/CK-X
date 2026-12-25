#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy slowapi -n slowapi -o json 2>/dev/null) || fail "Deployment slowapi not found in namespace slowapi"
# a huge threshold or delay only postpones the restarts
jq -e 'any(.spec.template.spec.containers[] | select(.name=="api") | .livenessProbe // empty; (.failureThreshold // 3)<=5 and (.initialDelaySeconds // 0)<=30 and (.timeoutSeconds // 1)>=3)' <<<"$d" >/dev/null \
    || fail "liveness probe needs timeoutSeconds>=3, failureThreshold<=5 and initialDelaySeconds<=30"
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

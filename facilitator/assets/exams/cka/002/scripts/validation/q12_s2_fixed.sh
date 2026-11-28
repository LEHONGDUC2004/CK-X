#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy etl -n etl12 >/dev/null 2>&1 || fail "Deployment etl not found in namespace etl12"
rollout_ok etl etl12 || fail "Deployment etl is not fully rolled out"
p=$(live_pods etl etl12 | head -1)
sleep 8
s=$(kubectl get pod $p -n etl12 -o json | jq -r '[.status.containerStatuses[] | "\(.name)=\(.ready)/\(.restartCount)"] | sort | join(" ")')
[[ $s == "fetch=true/0 transform=true/0" ]] || fail "Pod $p: $s (expected both containers ready without restarts)"
kubectl logs $p -n etl12 -c transform 2>/dev/null | grep -q transformed || fail "container transform did not process its input"

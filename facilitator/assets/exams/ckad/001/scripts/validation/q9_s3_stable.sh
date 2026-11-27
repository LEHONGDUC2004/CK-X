#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy slowstart -n startup >/dev/null 2>&1 || fail "Deployment slowstart not found in namespace startup"
# Judge only a Pod older than 75s: an unfixed Pod fails liveness at ~10s and restarts after the 30s grace period (~40s)
for _ in $(seq 1 30); do
    p=$(live_pods slowstart startup | head -1)
    s=$(kubectl get pod "$p" -n startup -o json 2>/dev/null | jq -r '"\((now - (.metadata.creationTimestamp | fromdateiso8601)) | floor)|\(.status.containerStatuses[0].ready)|\(.status.containerStatuses[0].restartCount)"')
    IFS='|' read -r age ready restarts <<<"$s"
    if [[ ${age:-0} -ge 75 ]]; then
        [[ $ready == true && $restarts == 0 ]] && rollout_ok slowstart startup && exit 0
        fail "Pod $p is not Ready without restarts after ${age}s (ready=$ready restarts=$restarts)"
    fi
    sleep 4
done
fail "No stable slowstart Pod found"

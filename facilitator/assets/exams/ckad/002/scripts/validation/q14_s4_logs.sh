#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy reporter -n reports >/dev/null 2>&1 || fail "Deployment reporter not found in namespace reports"
for _ in $(seq 1 10); do
    for p in $(live_pods reporter reports); do
        kubectl logs "$p" -n reports --tail=3 2>/dev/null | grep -q '"PodList"' && exit 0
    done
    sleep 3
done
fail "The reporter Pod still cannot list Pods (its log shows no PodList)"

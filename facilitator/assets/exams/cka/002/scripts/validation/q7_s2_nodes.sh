#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get ds node-agent -n agents7 >/dev/null 2>&1 || fail "DaemonSet node-agent not found in namespace agents7"
for _ in $(seq 1 20); do
    got=$(kubectl get pods -n agents7 -o json | jq -r '[.items[] | select(.status.phase=="Running" and all(.status.containerStatuses[]?; .ready)) | .spec.nodeName] | sort | join(" ")')
    [[ $got == "cluster2-control-plane cluster2-worker" ]] && exit 0; sleep 3
done
fail "ready node-agent Pods run on '$got' (expected cluster2-control-plane and cluster2-worker)"

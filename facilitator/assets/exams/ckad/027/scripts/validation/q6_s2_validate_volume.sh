#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
j=$(kubectl -n drill-pod get pod log-pod -o json 2>/dev/null) || exit 1
echo "$j" | jq -e "[.spec.volumes[] | select(.name==\"logs\" and .emptyDir != null)] | length == 1" >/dev/null || { echo "ERR: emptyDir volume named logs not found"; exit 1; }
m=$(echo "$j" | jq "[.spec.containers[] | select(.name==\"app\" or .name==\"tailer\") | .volumeMounts[]? | select(.name==\"logs\" and .mountPath==\"/var/log/app\")] | length")
[ "$m" = "2" ] || { echo "ERR: both containers must mount logs at /var/log/app (found $m)"; exit 1; }
echo "OK"; exit 0

#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
kubectl -n drill-batch wait --for=condition=complete job/count-job --timeout=60s >/dev/null 2>&1 || { echo "ERR: count-job did not complete"; exit 1; }
s=$(kubectl -n drill-batch get job count-job -o jsonpath="{.status.succeeded}"); [ "$s" = "3" ] || { echo "ERR: succeeded=$s"; exit 1; }
kubectl -n drill-batch logs job/count-job 2>/dev/null | grep -q "Hello from count-job" || { echo "ERR: logs do not contain Hello from count-job"; exit 1; }
echo "OK"; exit 0

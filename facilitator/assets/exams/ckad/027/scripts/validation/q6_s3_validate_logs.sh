#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
r=$(kubectl -n drill-pod get pod log-pod -o jsonpath="{.status.phase}" 2>/dev/null); [ "$r" = "Running" ] || { echo "ERR: log-pod is $r"; exit 1; }
l=$(kubectl -n drill-pod logs log-pod -c tailer --tail=5 2>/dev/null)
[ -n "$l" ] || { echo "ERR: tailer container has no output; is app writing /var/log/app/app.log?"; exit 1; }
echo "OK"; exit 0

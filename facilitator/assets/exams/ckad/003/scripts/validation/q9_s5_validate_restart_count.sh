#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
# Only meaningful once the container runs: a crashing Pod starts below 5 restarts too
rc=$(kubectl get pod crash-app -n ember -o jsonpath='{.status.containerStatuses[0].restartCount}' 2>/dev/null)
st=$(kubectl get pod crash-app -n ember -o jsonpath='{.status.containerStatuses[0].state.running.startedAt}' 2>/dev/null)
if [ -n "$st" ] && [ -n "$rc" ] && [ "$rc" -lt 5 ] 2>/dev/null; then
  echo "Success: restart count $rc (<5)"
  exit 0
else
  echo "Error: restart count is '$rc' (container running: ${st:-no}), expected a running container with <5 restarts"
  exit 1
fi

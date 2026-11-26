#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
# A Pod in CrashLoopBackOff still reports phase Running, so its container must be running too
ph=$(kubectl get pod crash-app -n ember -o jsonpath='{.status.phase}' 2>/dev/null)
st=$(kubectl get pod crash-app -n ember -o jsonpath='{.status.containerStatuses[0].state.running.startedAt}' 2>/dev/null)
if [ "$ph" = "Running" ] && [ -n "$st" ]; then
  echo "Success: pod Running"
  exit 0
else
  echo "Error: pod phase is '$ph' and its container is not running, expected Running"
  exit 1
fi

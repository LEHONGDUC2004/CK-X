#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
if ! kubectl get pod data-processor -n sentinel >/dev/null 2>&1; then
  echo "Error: pod data-processor not found in sentinel"; exit 1
fi
# The phase stays Running during CrashLoopBackOff: require Ready and a container that has stayed up 10s+
ready=$(kubectl get pod data-processor -n sentinel -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null)
started=$(kubectl get pod data-processor -n sentinel -o jsonpath='{.status.containerStatuses[0].state.running.startedAt}' 2>/dev/null)
up=0; [ -n "$started" ] && up=$(( $(date +%s) - $(date -d "$started" +%s) ))
if [ "$ready" = "True" ] && [ "$up" -ge 10 ]; then
  echo "Success: pod data-processor is Running and Ready (up ${up}s)"; exit 0
fi
echo "Error: pod data-processor is not running steadily (Ready=${ready:-none}, container up ${up}s)"; exit 1

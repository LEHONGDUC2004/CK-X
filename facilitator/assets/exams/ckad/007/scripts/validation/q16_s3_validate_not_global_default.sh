#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
val=$(kubectl get priorityclass critical-priority -o jsonpath='{.globalDefault}' 2>/dev/null)
if kubectl get priorityclass critical-priority >/dev/null 2>&1 && [ "$val" != "true" ]; then echo "Success: globalDefault is not true (got '$val')"; exit 0; else echo "Error: priorityclass critical-priority is missing or has globalDefault true"; exit 1; fi

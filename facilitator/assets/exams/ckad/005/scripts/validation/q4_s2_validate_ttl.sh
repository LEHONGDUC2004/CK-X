#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
v=$(kubectl get job cleanup-job -n stripe -o jsonpath='{.spec.ttlSecondsAfterFinished}' 2>/dev/null)
if [ "$v" = "86400" ]; then echo "Success: ttlSecondsAfterFinished 86400"; exit 0; else echo "Error: ttlSecondsAfterFinished='$v' expected 86400"; exit 1; fi

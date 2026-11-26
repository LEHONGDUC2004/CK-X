#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
if ! kubectl get pod echo-pod -n current >/dev/null 2>&1; then
  echo "Error: Pod echo-pod not found in current (create it with --restart=Never and without --rm)"; exit 1
fi
if kubectl logs echo-pod -n current 2>/dev/null | grep -q 'hello world'; then
  echo "Success: Pod echo-pod printed hello world"; exit 0
fi
echo "Error: Pod echo-pod did not print 'hello world'"; exit 1

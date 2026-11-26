#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
# Endpoints alone also exist for the blue pods: every endpoint must be a version=green pod
pods=$(kubectl get endpoints web-service -n stripe -o jsonpath='{.subsets[*].addresses[*].targetRef.name}' 2>/dev/null)
if [ -z "$pods" ]; then echo "Error: service has no endpoints"; exit 1; fi
for p in $pods; do
  v=$(kubectl get pod "$p" -n stripe -o jsonpath='{.metadata.labels.version}' 2>/dev/null)
  if [ "$v" != "green" ]; then echo "Error: endpoint pod $p has version '$v', expected green"; exit 1; fi
done
echo "Success: all service endpoints are green pods"; exit 0

#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
if ! kubectl get deployment health-app -n tower >/dev/null 2>&1; then echo "Error: deployment health-app not found"; exit 1; fi
# Pods pass readiness between liveness restarts, so count them only once the probe port is fixed
port=$(kubectl get deployment health-app -n tower -o jsonpath='{.spec.template.spec.containers[0].livenessProbe.httpGet.port}' 2>/dev/null)
r=$(kubectl get deployment health-app -n tower -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
if [ "$port" = "80" ] && [ -n "$r" ] && [ "$r" -ge 1 ] 2>/dev/null; then echo "Success: health-app has $r ready replicas with the fixed probe"; exit 0
else echo "Error: health-app has no running pods with the fixed liveness probe (probe port '$port', ready '${r:-0}')"; exit 1; fi

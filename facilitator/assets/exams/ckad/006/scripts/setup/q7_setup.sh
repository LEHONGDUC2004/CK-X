#!/bin/bash
# Q7: Deployment web without resource requests.
kubectl delete namespace autoscale --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace autoscale >/dev/null
kubectl -n autoscale create deployment web --image=nginx:1.25-alpine --replicas=2 >/dev/null
exit 0

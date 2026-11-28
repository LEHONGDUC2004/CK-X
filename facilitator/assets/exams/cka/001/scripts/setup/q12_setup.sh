#!/bin/bash
# Q12: Deployment web without a Service.
kubectl delete namespace nodeport --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace nodeport >/dev/null
kubectl -n nodeport create deployment web --image=nginx:1.25-alpine --replicas=2 >/dev/null
exit 0

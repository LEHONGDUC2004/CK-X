#!/bin/bash
# Q18: Deployment chat without Services.
kubectl delete namespace chat --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace chat >/dev/null
kubectl -n chat create deployment chat --image=nginx:1.25-alpine --replicas=3 >/dev/null
exit 0

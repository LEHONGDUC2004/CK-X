#!/bin/bash
# Q2: no node has label disktype; Deployment cache without placement rules.
kubectl label nodes --all disktype- >/dev/null 2>&1
kubectl taint node cluster1-worker2 dedicated- >/dev/null 2>&1
kubectl delete namespace ml --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace ml >/dev/null
kubectl -n ml create deployment cache --image=nginx:1.25-alpine --replicas=2 >/dev/null
exit 0

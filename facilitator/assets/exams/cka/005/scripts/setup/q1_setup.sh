#!/bin/bash
kubectl label nodes --all zone- >/dev/null 2>&1
kubectl label node cluster1-worker zone=a >/dev/null
kubectl delete namespace ha1 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace ha1 >/dev/null
kubectl -n ha1 create deployment web-ha --image=nginx:1.25-alpine --replicas=2 >/dev/null
exit 0

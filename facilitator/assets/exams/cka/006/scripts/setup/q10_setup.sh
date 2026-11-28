#!/bin/bash
kubectl delete namespace taint10 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace taint10 >/dev/null
kubectl -n taint10 create deployment edge --image=nginx:1.25-alpine >/dev/null
exit 0

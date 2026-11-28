#!/bin/bash
# Q16: empty namespace private.
kubectl delete namespace private --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace private >/dev/null
for _ in $(seq 1 20); do kubectl get serviceaccount default -n private >/dev/null 2>&1 && break; sleep 1; done
exit 0

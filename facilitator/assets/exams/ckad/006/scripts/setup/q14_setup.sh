#!/bin/bash
# Q14: ServiceAccount ci-bot without permissions.
kubectl delete namespace ci --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace ci >/dev/null
kubectl -n ci create serviceaccount ci-bot >/dev/null
kubectl -n ci create deployment builder --image=nginx:1.25-alpine >/dev/null
rm -rf /opt/course/14 && mkdir -p /opt/course/14
exit 0

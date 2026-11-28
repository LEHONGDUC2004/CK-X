#!/bin/bash
kubectl delete namespace ci8 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace ci8 >/dev/null
kubectl -n ci8 create serviceaccount deploy-bot >/dev/null
kubectl -n ci8 create deployment app --image=nginx:1.25-alpine >/dev/null
rm -rf /opt/course/8 && mkdir -p /opt/course/8
exit 0

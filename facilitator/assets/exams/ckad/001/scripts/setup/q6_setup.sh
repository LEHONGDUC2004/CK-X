#!/bin/bash
# Q6: Deployment cart to update with a recorded change cause.
kubectl delete namespace cart --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace cart >/dev/null
rm -rf /opt/course/6 && mkdir -p /opt/course/6
kubectl create deployment cart -n cart --image=nginx:1.25-alpine --replicas=2 >/dev/null
exit 0

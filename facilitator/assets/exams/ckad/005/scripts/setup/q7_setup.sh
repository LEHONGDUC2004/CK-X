#!/bin/bash
# Q7: revision 1 works, revision 2 uses an image tag that does not exist.
kubectl delete namespace rollout --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace rollout >/dev/null
rm -rf /opt/course/7 && mkdir -p /opt/course/7
kubectl -n rollout create deployment catalog --image=nginx:1.25-alpine --replicas=3 >/dev/null
kubectl -n rollout rollout status deploy/catalog --timeout=120s >/dev/null 2>&1
kubectl -n rollout set image deploy/catalog nginx=nginx:1.27-alpine-broken >/dev/null
exit 0

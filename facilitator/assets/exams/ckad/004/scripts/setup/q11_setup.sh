#!/bin/bash
# Q11: three Deployments, worker has a typo in its image tag.
kubectl delete namespace stage --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace stage >/dev/null
rm -rf /opt/course/11 && mkdir -p /opt/course/11
kubectl -n stage create deployment front --image=nginx:1.25-alpine >/dev/null
kubectl -n stage create deployment back --image=nginx:1.25-alpine >/dev/null
kubectl -n stage create deployment worker --image=nginx:1.25-alpinee >/dev/null
# wait until the failed pull shows up as a Warning event
for _ in $(seq 1 30); do kubectl -n stage get events --field-selector type=Warning -o name 2>/dev/null | grep -q . && break; sleep 2; done
exit 0

#!/bin/bash
kubectl delete namespace team2 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace team2 >/dev/null
rm -rf /opt/course/2 && mkdir -p /opt/course/2
kubectl -n team2 create quota compute --hard=limits.memory=1Gi,requests.memory=512Mi,pods=5 >/dev/null
kubectl -n team2 create deployment burst --image=nginx:1.25-alpine --replicas=3 >/dev/null
exit 0

#!/bin/bash
# Q5: Deployment catalog; two changes must land in one revision (pause/resume).
kubectl delete namespace shopfront --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace shopfront >/dev/null
kubectl create deployment catalog -n shopfront --image=nginx:1.25-alpine --replicas=2 >/dev/null
kubectl -n shopfront rollout status deploy catalog --timeout=120s >/dev/null 2>&1
# trap: changes do not reach the Pods until the candidate resumes the rollout
kubectl -n shopfront rollout pause deploy catalog >/dev/null
exit 0

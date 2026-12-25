#!/bin/bash
# Q14: namespace with one old Pod (created before any LimitRange, so BestEffort); candidate sets defaults, a quota, and reports QoS.
kubectl delete namespace team --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace team >/dev/null
rm -rf /opt/course/14 && mkdir -p /opt/course/14
for _ in $(seq 1 30); do kubectl get sa default -n team >/dev/null 2>&1 && break; sleep 1; done
kubectl -n team run old-cron --image=busybox:1.36 --command -- sleep 1d >/dev/null
exit 0

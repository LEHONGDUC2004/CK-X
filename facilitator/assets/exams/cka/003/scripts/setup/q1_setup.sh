#!/bin/bash
kubectl taint nodes cluster1-worker2 dedicated- >/dev/null 2>&1
kubectl delete namespace batch1 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace batch1 >/dev/null
kubectl -n batch1 create deployment batch-runner --image=busybox:1.36 --replicas=2 -- sh -c 'exec sleep 86400' >/dev/null
exit 0

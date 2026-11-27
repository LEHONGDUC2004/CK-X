#!/bin/bash
# Q2: empty namespace; candidate creates a StatefulSet with per-Pod storage.
kubectl delete namespace kvstore --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace kvstore >/dev/null
exit 0

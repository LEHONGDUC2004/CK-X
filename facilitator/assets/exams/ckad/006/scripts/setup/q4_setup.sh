#!/bin/bash
# Q4: empty namespace shards.
kubectl delete namespace shards --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace shards >/dev/null
rm -rf /opt/course/4 && mkdir -p /opt/course/4
exit 0

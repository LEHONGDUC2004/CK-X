#!/bin/bash
# Q3: empty namespace; candidate writes and runs a parallel Job.
kubectl delete namespace batch --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace batch >/dev/null
rm -rf /opt/course/3 && mkdir -p /opt/course/3
exit 0

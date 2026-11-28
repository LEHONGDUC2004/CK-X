#!/bin/bash
# Q15: empty namespace sandbox.
kubectl delete namespace sandbox --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace sandbox >/dev/null
rm -rf /opt/course/15 && mkdir -p /opt/course/15
exit 0

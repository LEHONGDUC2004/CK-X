#!/bin/bash
# Q13: CI system needs a long-lived token for a ServiceAccount that Pods do not auto-mount.
kubectl delete namespace ci --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace ci >/dev/null
rm -rf /opt/course/13 && mkdir -p /opt/course/13
exit 0

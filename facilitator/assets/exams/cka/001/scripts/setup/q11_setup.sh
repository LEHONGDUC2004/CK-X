#!/bin/bash
# Q11: namespace dev with a Pod; no user ana yet.
kubectl delete csr ana --ignore-not-found >/dev/null 2>&1
kubectl delete namespace dev --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace dev >/dev/null
for _n in dev; do for _ in $(seq 1 30); do kubectl -n $_n get serviceaccount default >/dev/null 2>&1 && break; sleep 1; done; done  # ckx-wait-sa: bare Pods need the default ServiceAccount
kubectl -n dev run probe --image=busybox:1.36 -- sh -c 'exec sleep 86400' >/dev/null
rm -rf /opt/course/11 && mkdir -p /opt/course/11
exit 0

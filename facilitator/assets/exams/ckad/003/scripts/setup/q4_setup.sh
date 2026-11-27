#!/bin/bash
# Q4: empty namespace; candidate creates a static PV, a claim bound to it and a Pod.
kubectl delete namespace archive --ignore-not-found --wait=true >/dev/null 2>&1
kubectl delete pv archive-pv --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace archive >/dev/null
exit 0

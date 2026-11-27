#!/bin/bash
# Q14: empty namespace; candidate sets container defaults and a quota.
kubectl delete namespace team --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace team >/dev/null
exit 0

#!/bin/bash
# Q1: empty namespace ops.
kubectl delete namespace ops --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace ops >/dev/null
exit 0

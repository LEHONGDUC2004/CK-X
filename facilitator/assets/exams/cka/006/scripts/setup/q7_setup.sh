#!/bin/bash
kubectl delete namespace logs7 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace logs7 >/dev/null
kubectl -n logs7 create serviceaccount debugger >/dev/null
exit 0

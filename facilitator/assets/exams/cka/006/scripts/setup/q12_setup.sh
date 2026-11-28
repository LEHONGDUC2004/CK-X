#!/bin/bash
kubectl delete namespace dns12 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace dns12 >/dev/null
exit 0

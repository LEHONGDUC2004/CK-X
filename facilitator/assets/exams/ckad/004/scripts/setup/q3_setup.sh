#!/bin/bash
# Q3: empty namespace shared.
kubectl delete namespace shared --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace shared >/dev/null
exit 0

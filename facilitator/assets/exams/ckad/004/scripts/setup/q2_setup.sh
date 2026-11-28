#!/bin/bash
# Q2: empty namespace docs.
kubectl delete namespace docs --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace docs >/dev/null
exit 0

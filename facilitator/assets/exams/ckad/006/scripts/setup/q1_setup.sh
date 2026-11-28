#!/bin/bash
# Q1: empty namespace rotate.
kubectl delete namespace rotate --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace rotate >/dev/null
exit 0

#!/bin/bash
kubectl delete namespace agents7 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace agents7 >/dev/null
exit 0

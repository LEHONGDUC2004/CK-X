#!/bin/bash
kubectl delete namespace logs5 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace logs5 >/dev/null
exit 0

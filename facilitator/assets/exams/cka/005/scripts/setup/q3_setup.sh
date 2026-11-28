#!/bin/bash
kubectl delete namespace topo3 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl delete storageclass worker1-only --ignore-not-found >/dev/null 2>&1
kubectl create namespace topo3 >/dev/null
exit 0

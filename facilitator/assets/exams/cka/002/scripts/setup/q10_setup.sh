#!/bin/bash
kubectl delete clusterrolebinding prom-view --ignore-not-found >/dev/null 2>&1
kubectl delete clusterrole monitoring-view pod-view node-view --ignore-not-found >/dev/null 2>&1
kubectl delete namespace monitoring2 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace monitoring2 >/dev/null
kubectl -n monitoring2 create serviceaccount prom >/dev/null
exit 0

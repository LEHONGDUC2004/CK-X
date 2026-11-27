#!/bin/bash
# Q13: ServiceAccount auditor needs cluster-wide namespace read and ConfigMap edit in its namespace.
kubectl delete namespace audit --ignore-not-found --wait=true >/dev/null 2>&1
kubectl delete clusterrole ns-reader --ignore-not-found >/dev/null 2>&1
kubectl delete clusterrolebinding auditor-ns-reader --ignore-not-found >/dev/null 2>&1
kubectl create namespace audit >/dev/null
kubectl -n audit create sa auditor >/dev/null
exit 0

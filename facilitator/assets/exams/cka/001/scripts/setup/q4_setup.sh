#!/bin/bash
# Q4: no StorageClass retain-sc; leftover PVs of earlier runs removed.
kubectl delete namespace archive --ignore-not-found --wait=true >/dev/null 2>&1
for pv in $(kubectl get pv -o json | jq -r '.items[] | select(.spec.storageClassName=="retain-sc") | .metadata.name'); do kubectl delete pv $pv --wait=false >/dev/null 2>&1; done
kubectl delete storageclass retain-sc --ignore-not-found >/dev/null 2>&1
kubectl create namespace archive >/dev/null
rm -rf /opt/course/4 && mkdir -p /opt/course/4
exit 0

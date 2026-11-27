#!/bin/bash
# Q12: config and credentials to be combined in one projected volume.
kubectl delete namespace portal --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace portal >/dev/null
kubectl -n portal create configmap portal-config --from-literal=settings.json='{"theme":"dark","items":20}' >/dev/null
kubectl -n portal create secret generic portal-creds --from-literal=token=pt-7f3a91 >/dev/null
kubectl -n portal create deployment portal --image=nginx:1.25-alpine >/dev/null
exit 0

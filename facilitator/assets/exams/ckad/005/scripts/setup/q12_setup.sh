#!/bin/bash
# Q12: ServiceAccount reader without permissions; two Secrets in team-x.
kubectl delete clusterrolebinding -l ckx=q12 --ignore-not-found >/dev/null 2>&1
for ns in team-x metrics; do kubectl delete namespace $ns --ignore-not-found --wait=true >/dev/null 2>&1; kubectl create namespace $ns >/dev/null; done
kubectl -n team-x create serviceaccount reader >/dev/null
kubectl -n team-x create secret generic app-config --from-literal=mode=prod >/dev/null
kubectl -n team-x create secret generic db-root --from-literal=password=r00t >/dev/null
exit 0

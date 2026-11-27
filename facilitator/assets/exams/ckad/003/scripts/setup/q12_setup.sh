#!/bin/bash
# Q12: settings in a ConfigMap and a key in a Secret, to be provided as environment.
kubectl delete namespace settings --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace settings >/dev/null
kubectl -n settings create configmap app-settings --from-literal=THEME=dark --from-literal=PAGE_SIZE=20 >/dev/null
kubectl -n settings create secret generic api-key --from-literal=KEY=k-123 >/dev/null
kubectl -n settings create deployment portal-ui --image=nginx:1.25-alpine >/dev/null
exit 0

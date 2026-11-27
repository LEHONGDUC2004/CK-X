#!/bin/bash
# Q16: Deployment pricer reads its rates from a mutable ConfigMap.
kubectl delete namespace pricing --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace pricing >/dev/null
kubectl -n pricing create configmap rates-v1 --from-literal=RATE=1.0 >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: pricer, namespace: pricing}
spec:
  replicas: 1
  selector:
    matchLabels: {app: pricer}
  template:
    metadata:
      labels: {app: pricer}
    spec:
      containers:
      - name: pricer
        image: busybox:1.36
        command: ["sleep", "1d"]
        envFrom: [{configMapRef: {name: rates-v1}}]
YAML
exit 0

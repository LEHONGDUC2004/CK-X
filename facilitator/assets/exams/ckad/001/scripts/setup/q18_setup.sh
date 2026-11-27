#!/bin/bash
# Q18: Service ledger points at a container port name that does not exist.
kubectl delete namespace ledger --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace ledger >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: ledger, namespace: ledger}
spec:
  replicas: 2
  selector:
    matchLabels: {app: ledger}
  template:
    metadata:
      labels: {app: ledger}
    spec:
      containers:
      - name: ledger
        image: nginx:1.25-alpine
        ports: [{name: http, containerPort: 80}]
---
apiVersion: v1
kind: Service
metadata: {name: ledger, namespace: ledger}
spec:
  selector: {app: ledger}
  ports: [{port: 80, targetPort: web}]
YAML
exit 0

#!/bin/bash
# Q2: StatefulSet ledger, 3 replicas, default update strategy.
kubectl delete namespace ledger --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace ledger >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: Service
metadata: {name: ledger, namespace: ledger}
spec:
  clusterIP: None
  selector: {app: ledger}
  ports: [{port: 80}]
---
apiVersion: apps/v1
kind: StatefulSet
metadata: {name: ledger, namespace: ledger}
spec:
  serviceName: ledger
  replicas: 3
  selector:
    matchLabels: {app: ledger}
  template:
    metadata:
      labels: {app: ledger}
    spec:
      containers:
      - name: nginx
        image: nginx:1.25-alpine
YAML
kubectl -n ledger rollout status sts/ledger --timeout=120s >/dev/null 2>&1
exit 0

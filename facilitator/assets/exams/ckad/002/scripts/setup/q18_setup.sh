#!/bin/bash
# Q18: Service store has a wrong selector and a wrong targetPort.
kubectl delete namespace store --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace store >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: store, namespace: store}
spec:
  replicas: 2
  selector:
    matchLabels: {app: store, tier: web}
  template:
    metadata:
      labels: {app: store, tier: web}
    spec:
      containers:
      - name: web
        image: nginx:1.25-alpine
        ports: [{containerPort: 80}]
---
apiVersion: v1
kind: Service
metadata: {name: store, namespace: store}
spec:
  selector: {app: shop}
  ports: [{port: 80, targetPort: 8080}]
YAML
exit 0

#!/bin/bash
# Q5: blue Deployment live behind Service pay; candidate does a blue/green switch.
kubectl delete namespace payments --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace payments >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: pay-blue, namespace: payments}
spec:
  replicas: 3
  selector:
    matchLabels: {app: pay, color: blue}
  template:
    metadata:
      labels: {app: pay, color: blue}
    spec:
      containers:
      - name: pay
        image: nginx:1.25-alpine
        ports: [{containerPort: 80}]
---
apiVersion: v1
kind: Service
metadata: {name: pay, namespace: payments}
spec:
  selector: {app: pay, color: blue}
  ports: [{port: 80, targetPort: 80}]
YAML
exit 0

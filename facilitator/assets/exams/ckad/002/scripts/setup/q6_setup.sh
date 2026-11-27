#!/bin/bash
# Q6: web-v1 behind Service web; candidate adds a canary Deployment.
kubectl delete namespace canary --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace canary >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web-v1
  namespace: canary
spec:
  replicas: 4
  selector:
    matchLabels: {app: web, version: v1}
  template:
    metadata:
      labels: {app: web, version: v1}
    spec:
      containers:
      - name: web
        image: nginx:1.25-alpine
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: web
  namespace: canary
spec:
  selector: {app: web}
  ports:
  - port: 80
    targetPort: 80
YAML
exit 0

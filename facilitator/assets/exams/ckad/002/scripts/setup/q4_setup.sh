#!/bin/bash
# Q4: Deployment without storage; candidate adds a PVC and a seeding initContainer.
kubectl delete namespace catalog --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace catalog >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: catalog
  namespace: catalog
spec:
  replicas: 1
  selector:
    matchLabels: {app: catalog}
  template:
    metadata:
      labels: {app: catalog}
    spec:
      containers:
      - name: web
        image: nginx:1.25-alpine
        ports:
        - containerPort: 80
YAML
exit 0

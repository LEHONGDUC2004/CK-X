#!/bin/bash
# Q8: Deployment queue with default strategy.
kubectl delete namespace queue --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace queue >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: queue, namespace: queue}
spec:
  replicas: 4
  selector:
    matchLabels: {app: queue}
  template:
    metadata:
      labels: {app: queue}
    spec:
      containers:
      - name: queue
        image: nginx:1.25-alpine
YAML
exit 0

#!/bin/bash
# Q9: liveness probe points at 8080, nginx listens on 80.
kubectl delete namespace pinger --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace pinger >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: pinger, namespace: pinger}
spec:
  replicas: 2
  selector:
    matchLabels: {app: pinger}
  template:
    metadata:
      labels: {app: pinger}
    spec:
      containers:
      - name: app
        image: nginx:1.25-alpine
        ports: [{name: http, containerPort: 80}]
        livenessProbe:
          httpGet: {path: /, port: 8080}
          initialDelaySeconds: 3
          periodSeconds: 5
          failureThreshold: 2
YAML
exit 0

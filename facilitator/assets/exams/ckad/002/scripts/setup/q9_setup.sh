#!/bin/bash
# Q9: readiness probe points at a wrong path and port, so no Pod becomes Ready.
kubectl delete namespace checkout --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace checkout >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
  namespace: checkout
spec:
  replicas: 2
  selector:
    matchLabels: {app: checkout}
  template:
    metadata:
      labels: {app: checkout}
    spec:
      containers:
      - name: web
        image: nginx:1.25-alpine
        ports:
        - name: http
          containerPort: 80
        readinessProbe:
          httpGet:
            path: /healthz
            port: 8080
          periodSeconds: 5
YAML
exit 0

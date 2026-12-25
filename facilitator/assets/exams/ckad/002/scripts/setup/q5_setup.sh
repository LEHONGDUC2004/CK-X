#!/bin/bash
# Q5: Deployment api with 3 revisions; the latest one uses an image that does not exist.
kubectl delete namespace api --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace api >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: api
spec:
  replicas: 3
  # not the default 25%/25%, which would already satisfy the task
  strategy:
    rollingUpdate: {maxSurge: 50%, maxUnavailable: 50%}
  selector:
    matchLabels: {app: api}
  template:
    metadata:
      labels: {app: api}
    spec:
      containers:
      - name: api
        image: nginx:1.25-alpine
        ports:
        - containerPort: 80
YAML
kubectl -n api rollout status deploy api --timeout=120s >/dev/null 2>&1
kubectl -n api set image deploy/api api=nginx:1.26-alpine >/dev/null
kubectl -n api rollout status deploy api --timeout=120s >/dev/null 2>&1
kubectl -n api set image deploy/api api=nginx:1.99-broken >/dev/null
exit 0

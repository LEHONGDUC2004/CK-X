#!/bin/bash
# Q3: api crashes because Service db does not exist yet.
kubectl delete namespace orders --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace orders >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: db, namespace: orders}
spec:
  replicas: 1
  selector:
    matchLabels: {app: db}
  template:
    metadata:
      labels: {app: db}
    spec:
      containers:
      - name: db
        image: postgres:16-alpine
        env: [{name: POSTGRES_PASSWORD, value: ckx}]
        ports: [{containerPort: 5432}]
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: api, namespace: orders}
spec:
  replicas: 1
  selector:
    matchLabels: {app: api}
  template:
    metadata:
      labels: {app: api}
    spec:
      containers:
      - name: api
        image: busybox:1.36
        command: ["sh", "-c", "nc -z -w 3 db 5432 || { echo 'cannot reach db:5432'; exit 1; }; echo connected; sleep 1d"]
YAML
exit 0

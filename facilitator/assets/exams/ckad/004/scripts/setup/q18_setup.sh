#!/bin/bash
# Q18: unlabeled Pod legacy-db (nginx on 5432); Service payments in namespace ext.
kubectl delete namespace legacy ext --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace legacy >/dev/null
kubectl create namespace ext >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata: {name: legacy-conf, namespace: legacy}
data:
  default.conf: |
    server { listen 5432; location / { return 200 "legacy-ok\n"; } }
---
apiVersion: v1
kind: Pod
metadata: {name: legacy-db, namespace: legacy}
spec:
  containers:
  - name: db
    image: nginx:1.25-alpine
    ports: [{containerPort: 5432}]
    volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]
  volumes: [{name: conf, configMap: {name: legacy-conf}}]
---
apiVersion: v1
kind: ConfigMap
metadata: {name: payments-conf, namespace: ext}
data:
  default.conf: |
    server { listen 80; location / { return 200 "payments-ok\n"; } }
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: payments, namespace: ext}
spec:
  replicas: 1
  selector:
    matchLabels: {app: payments}
  template:
    metadata:
      labels: {app: payments}
    spec:
      containers:
      - name: payments
        image: nginx:1.25-alpine
        volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]
      volumes: [{name: conf, configMap: {name: payments-conf}}]
---
apiVersion: v1
kind: Service
metadata: {name: payments, namespace: ext}
spec:
  selector: {app: payments}
  ports: [{port: 80, targetPort: 80}]
YAML
kubectl -n legacy wait --for=condition=Ready pod/legacy-db --timeout=90s >/dev/null 2>&1
exit 0

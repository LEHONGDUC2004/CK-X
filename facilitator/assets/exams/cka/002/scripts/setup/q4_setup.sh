#!/bin/bash
# Q4: db (nginx on 5432) in db4; clients in app4 (team=app) and rogue4.
kubectl delete namespace db4 app4 rogue4 --ignore-not-found --wait=true >/dev/null 2>&1
for ns in db4 app4 rogue4; do kubectl create namespace $ns >/dev/null; done
for _n in db4 app4 rogue4; do for _ in $(seq 1 30); do kubectl -n $_n get serviceaccount default >/dev/null 2>&1 && break; sleep 1; done; done  # ckx-wait-sa: bare Pods need the default ServiceAccount
kubectl label namespace app4 team=app >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata: {name: db-conf, namespace: db4}
data:
  default.conf: |
    server { listen 5432; location / { return 200 "db-ok\n"; } }
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: db, namespace: db4}
spec:
  replicas: 1
  selector: {matchLabels: {app: db}}
  template:
    metadata: {labels: {app: db}}
    spec:
      containers: [{name: db, image: nginx:1.25-alpine, ports: [{containerPort: 5432}], volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]}]
      volumes: [{name: conf, configMap: {name: db-conf}}]
---
apiVersion: v1
kind: Service
metadata: {name: db, namespace: db4}
spec:
  selector: {app: db}
  ports: [{port: 5432}]
---
apiVersion: v1
kind: Pod
metadata: {name: client, namespace: app4}
spec:
  containers: [{name: c, image: curlimages/curl:8.11.0, command: ["sh", "-c", "while true; do sleep 3600; done"]}]
---
apiVersion: v1
kind: Pod
metadata: {name: client, namespace: rogue4}
spec:
  containers: [{name: c, image: curlimages/curl:8.11.0, command: ["sh", "-c", "while true; do sleep 3600; done"]}]
YAML
kubectl -n app4 wait --for=condition=Ready pod/client --timeout=120s >/dev/null 2>&1
kubectl -n rogue4 wait --for=condition=Ready pod/client --timeout=120s >/dev/null 2>&1
exit 0

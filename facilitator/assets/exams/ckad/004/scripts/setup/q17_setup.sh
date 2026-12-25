#!/bin/bash
# Q17: web, db (nginx on 5432) and other in vault; ext in outside.
kubectl delete namespace vault outside --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace vault >/dev/null
kubectl create namespace outside >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata: {name: db-conf, namespace: vault}
data:
  default.conf: |
    server { listen 5432; location / { return 200 "db-ok\n"; } }
---
apiVersion: v1
kind: Pod
metadata: {name: db, namespace: vault, labels: {app: db}}
spec:
  containers:
  - name: db
    image: nginx:1.25-alpine
    ports: [{containerPort: 5432}]
    volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]
  volumes: [{name: conf, configMap: {name: db-conf}}]
---
apiVersion: v1
kind: Service
metadata: {name: db, namespace: vault}
spec:
  selector: {app: db}
  ports: [{port: 5432, targetPort: 5432}]
---
apiVersion: v1
kind: Pod
metadata: {name: web, namespace: vault, labels: {app: web}}
spec:
  containers:
  - name: web
    image: curlimages/curl:8.11.0
    command: ["sh", "-c", "while true; do sleep 3600; done"]
---
apiVersion: v1
kind: Pod
metadata: {name: other, namespace: vault, labels: {app: other}}
spec:
  containers:
  - name: other
    image: curlimages/curl:8.11.0
    command: ["sh", "-c", "while true; do sleep 3600; done"]
---
apiVersion: v1
kind: ConfigMap
metadata: {name: ext-conf, namespace: outside}
data:
  default.conf: |
    server { listen 80; listen 5432; location / { return 200 "ext-ok\n"; } }
---
apiVersion: v1
kind: Pod
metadata: {name: ext, namespace: outside, labels: {app: ext}}
spec:
  containers:
  - name: ext
    image: nginx:1.25-alpine
    volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]
  volumes: [{name: conf, configMap: {name: ext-conf}}]
YAML
kubectl -n vault wait --for=condition=Ready pod --all --timeout=120s >/dev/null 2>&1
exit 0

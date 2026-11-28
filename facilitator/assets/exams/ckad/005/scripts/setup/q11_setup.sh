#!/bin/bash
# Q11: nginx on 8080, running as root without restrictions.
kubectl delete namespace hardened --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace hardened >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata: {name: nginx-conf, namespace: hardened}
data:
  default.conf: |
    server { listen 8080; location / { return 200 "hardened-ok\n"; } }
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: secure-web, namespace: hardened}
spec:
  replicas: 1
  selector:
    matchLabels: {app: secure-web}
  template:
    metadata:
      labels: {app: secure-web}
    spec:
      volumes:
      - name: conf
        configMap: {name: nginx-conf}
      containers:
      - name: nginx
        image: nginx:1.25-alpine
        ports: [{containerPort: 8080}]
        volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]
YAML
exit 0

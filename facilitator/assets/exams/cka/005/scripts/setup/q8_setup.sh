#!/bin/bash
# Q8: Service selector and targetPort wrong; readiness probe on a path that returns 404.
kubectl delete namespace shop8 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace shop8 >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata: {name: shop-conf, namespace: shop8}
data:
  default.conf: |
    server { listen 80; location = / { return 200 "shop-ok\n"; } location = /ready { return 200 "ready\n"; } location / { return 404; } }
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: shop, namespace: shop8}
spec:
  replicas: 2
  selector: {matchLabels: {app: shop}}
  template:
    metadata: {labels: {app: shop}}
    spec:
      containers:
      - name: shop
        image: nginx:1.25-alpine
        ports: [{containerPort: 80}]
        readinessProbe: {httpGet: {path: /healthz, port: 80}, periodSeconds: 5}
        volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]
      volumes: [{name: conf, configMap: {name: shop-conf}}]
---
apiVersion: v1
kind: Service
metadata: {name: shop, namespace: shop8}
spec:
  type: NodePort
  selector: {app: shop-web}
  ports: [{port: 80, targetPort: 8080, nodePort: 30500}]
YAML
exit 0

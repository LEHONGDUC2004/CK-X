#!/bin/bash
# Q5: shop-v1 with 10 replicas behind Service shop; ConfigMaps for v1 and v2.
kubectl delete namespace shop --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace shop >/dev/null
kubectl -n shop create configmap shop-v1-html --from-literal=index.html='shop v1' >/dev/null
kubectl -n shop create configmap shop-v2-html --from-literal=index.html='shop v2' >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: shop-v1, namespace: shop}
spec:
  replicas: 10
  selector:
    matchLabels: {app: shop, version: v1}
  template:
    metadata:
      labels: {app: shop, version: v1}
    spec:
      containers:
      - name: web
        image: nginx:1.25-alpine
        ports: [{containerPort: 80}]
        volumeMounts: [{name: html, mountPath: /usr/share/nginx/html}]
      volumes:
      - name: html
        configMap: {name: shop-v1-html}
---
apiVersion: v1
kind: Service
metadata: {name: shop, namespace: shop}
spec:
  selector: {app: shop}
  ports: [{port: 80, targetPort: 80}]
YAML
exit 0

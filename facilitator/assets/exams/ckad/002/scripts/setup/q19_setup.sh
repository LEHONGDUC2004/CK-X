#!/bin/bash
# Q19: two backends (web, api) that answer with their own name; candidate adds the Ingress.
kubectl delete namespace shop --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace shop >/dev/null
for app in web:80 api:8080; do
    n=${app%:*} p=${app#*:}
    kubectl apply -f - >/dev/null <<YAML
apiVersion: v1
kind: ConfigMap
metadata: {name: $n-conf, namespace: shop}
data:
  default.conf: |
    server { listen $p; location / { return 200 "$n-ok\n"; } }
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: $n, namespace: shop}
spec:
  replicas: 1
  selector:
    matchLabels: {app: $n}
  template:
    metadata:
      labels: {app: $n}
    spec:
      containers:
      - name: $n
        image: nginx:1.25-alpine
        ports: [{containerPort: $p}]
        volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]
      volumes:
      - name: conf
        configMap: {name: $n-conf}
---
apiVersion: v1
kind: Service
metadata: {name: $n, namespace: shop}
spec:
  selector: {app: $n}
  ports: [{port: $p, targetPort: $p}]
YAML
done
exit 0

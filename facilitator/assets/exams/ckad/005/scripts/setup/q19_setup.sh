#!/bin/bash
# Q19: green mounts a missing ConfigMap key and probes the wrong port; the Service selects both colors.
kubectl delete namespace checkout --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace checkout >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata: {name: blue-conf, namespace: checkout}
data:
  default.conf: |
    server { listen 80; location / { return 200 "blue\n"; } }
---
apiVersion: v1
kind: ConfigMap
metadata: {name: green-conf, namespace: checkout}
data:
  green.conf: |
    server { listen 80; location / { return 200 "green\n"; } location /ready { return 200 "ready\n"; } }
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: checkout-blue, namespace: checkout}
spec:
  replicas: 3
  selector:
    matchLabels: {app: checkout, version: blue}
  template:
    metadata:
      labels: {app: checkout, version: blue}
    spec:
      containers:
      - name: web
        image: nginx:1.25-alpine
        volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]
      volumes: [{name: conf, configMap: {name: blue-conf}}]
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: checkout-green, namespace: checkout}
spec:
  replicas: 3
  selector:
    matchLabels: {app: checkout, version: green}
  template:
    metadata:
      labels: {app: checkout, version: green}
    spec:
      containers:
      - name: web
        image: nginx:1.25-alpine
        volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]
        readinessProbe:
          httpGet: {path: /ready, port: 8080}
          periodSeconds: 5
      volumes:
      - name: conf
        configMap:
          name: green-conf
          items: [{key: default.conf, path: default.conf}]
---
apiVersion: v1
kind: Service
metadata: {name: checkout, namespace: checkout}
spec:
  selector: {app: checkout}
  ports: [{port: 80, targetPort: 80}]
YAML
exit 0

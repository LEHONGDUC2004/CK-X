#!/bin/bash
# Q19: blog and blog-api backends; blog-api Service has the wrong targetPort; Ingress blog-old points nowhere.
kubectl delete namespace blog --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace blog >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata: {name: blog-conf, namespace: blog}
data:
  default.conf: |
    server { listen 80; location / { return 200 "blog-home\n"; } }
---
apiVersion: v1
kind: ConfigMap
metadata: {name: blog-api-conf, namespace: blog}
data:
  default.conf: |
    server { listen 8080; location /api { return 200 "blog-api\n"; } location / { return 404; } }
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: blog, namespace: blog}
spec:
  replicas: 1
  selector:
    matchLabels: {app: blog}
  template:
    metadata:
      labels: {app: blog}
    spec:
      containers:
      - name: blog
        image: nginx:1.25-alpine
        ports: [{containerPort: 80}]
        volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]
      volumes: [{name: conf, configMap: {name: blog-conf}}]
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: blog-api, namespace: blog}
spec:
  replicas: 1
  selector:
    matchLabels: {app: blog-api}
  template:
    metadata:
      labels: {app: blog-api}
    spec:
      containers:
      - name: api
        image: nginx:1.25-alpine
        ports: [{containerPort: 8080}]
        volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]
      volumes: [{name: conf, configMap: {name: blog-api-conf}}]
---
apiVersion: v1
kind: Service
metadata: {name: blog, namespace: blog}
spec:
  selector: {app: blog}
  ports: [{name: http, port: 80, targetPort: 80}]
---
apiVersion: v1
kind: Service
metadata: {name: blog-api, namespace: blog}
spec:
  selector: {app: blog-api}
  ports: [{port: 8080, targetPort: 80}]
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata: {name: blog-old, namespace: blog}
spec:
  ingressClassName: traefik
  rules:
  - host: blog.local
    http:
      paths:
      - {path: /, pathType: Prefix, backend: {service: {name: blog-v1, port: {number: 80}}}}
YAML
exit 0

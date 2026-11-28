#!/bin/bash
# Q8: nginx on 8080 that starts after 10s and then creates /tmp/ready.
kubectl delete namespace probes6 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace probes6 >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata: {name: api-conf, namespace: probes6}
data:
  default.conf: |
    server { listen 8080; location /healthz { return 200 "ok\n"; } location / { return 200 "api\n"; } }
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: api, namespace: probes6}
spec:
  replicas: 2
  selector:
    matchLabels: {app: api}
  template:
    metadata:
      labels: {app: api}
    spec:
      containers:
      - name: api
        image: nginx:1.25-alpine
        command: ["sh", "-c", "sleep 10; (sleep 2; touch /tmp/ready) & exec nginx -g 'daemon off;'"]
        ports: [{name: http, containerPort: 8080}]
        volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]
      volumes: [{name: conf, configMap: {name: api-conf}}]
YAML
exit 0

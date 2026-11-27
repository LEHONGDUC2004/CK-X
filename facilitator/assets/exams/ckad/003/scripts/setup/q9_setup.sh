#!/bin/bash
# Q9: /ready only answers 200 when the probe sends header X-Probe: k8s.
kubectl delete namespace gw --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace gw >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata: {name: gateway-conf, namespace: gw}
data:
  default.conf: |
    server {
      listen 8080;
      location = /ready { if ($http_x_probe != "k8s") { return 503; } return 200 "ready\n"; }
      location / { return 200 "gateway-ok\n"; }
    }
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: gateway, namespace: gw}
spec:
  replicas: 2
  selector:
    matchLabels: {app: gateway}
  template:
    metadata:
      labels: {app: gateway}
    spec:
      containers:
      - name: gateway
        image: nginx:1.25-alpine
        ports: [{containerPort: 8080}]
        readinessProbe:
          httpGet: {path: /ready, port: 8080}
          periodSeconds: 5
        volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]
      volumes:
      - name: conf
        configMap: {name: gateway-conf}
YAML
exit 0

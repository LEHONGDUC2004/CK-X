#!/bin/bash
# Q19: three backends that answer with their own name.
kubectl delete namespace multi --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace multi >/dev/null
for n in api admin fallback; do
kubectl apply -f - >/dev/null <<YAML
apiVersion: v1
kind: ConfigMap
metadata: {name: $n-conf, namespace: multi}
data:
  default.conf: |
    server { listen 80; location / { return 200 "$n-ok\n"; } }
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: $n, namespace: multi}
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
        volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]
      volumes:
      - name: conf
        configMap: {name: $n-conf}
---
apiVersion: v1
kind: Service
metadata: {name: $n, namespace: multi}
spec:
  selector: {app: $n}
  ports: [{port: 80, targetPort: 80}]
YAML
done
exit 0

#!/bin/bash
# Q19: two backends and a certificate for secure.local; candidate adds a TLS Ingress.
kubectl delete namespace secure --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace secure >/dev/null
mkdir -p /opt/course/19
rm -f /opt/course/19/tls.crt /opt/course/19/tls.key
openssl req -x509 -nodes -newkey rsa:2048 -days 365 -subj "/CN=secure.local" -addext "subjectAltName=DNS:secure.local" \
    -keyout /opt/course/19/tls.key -out /opt/course/19/tls.crt >/dev/null 2>&1
for n in app docs; do
    kubectl apply -f - >/dev/null <<YAML
apiVersion: v1
kind: ConfigMap
metadata: {name: $n-conf, namespace: secure}
data:
  default.conf: |
    server { listen 80; location / { return 200 "$n-ok\n"; } }
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: $n, namespace: secure}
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
metadata: {name: $n, namespace: secure}
spec:
  selector: {app: $n}
  ports: [{port: 80, targetPort: 80}]
YAML
done
exit 0

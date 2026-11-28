#!/bin/bash
# Q16: Opaque Secret with wrong keys, Ingress TLS secret typo, backend port name that the Service does not have.
kubectl delete namespace secure16 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace secure16 >/dev/null
rm -rf /opt/course/16 && mkdir -p /opt/course/16
openssl req -x509 -nodes -newkey rsa:2048 -days 365 -subj "/CN=secure.shop.local" -addext "subjectAltName=DNS:secure.shop.local" \
    -keyout /opt/course/16/tls.key -out /opt/course/16/tls.crt >/dev/null 2>&1
kubectl -n secure16 create secret generic shop-tls --from-file=cert=/opt/course/16/tls.crt --from-file=key=/opt/course/16/tls.key >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata: {name: shop-conf, namespace: secure16}
data:
  default.conf: |
    server { listen 80; location / { return 200 "secure-shop\n"; } }
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: shop, namespace: secure16}
spec:
  replicas: 1
  selector:
    matchLabels: {app: shop}
  template:
    metadata:
      labels: {app: shop}
    spec:
      containers:
      - name: shop
        image: nginx:1.25-alpine
        volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]
      volumes: [{name: conf, configMap: {name: shop-conf}}]
---
apiVersion: v1
kind: Service
metadata: {name: shop, namespace: secure16}
spec:
  selector: {app: shop}
  ports: [{name: http, port: 80, targetPort: 80}]
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata: {name: shop, namespace: secure16}
spec:
  ingressClassName: traefik
  tls:
  - hosts: [secure.shop.local]
    secretName: shop-tls-cert
  rules:
  - host: secure.shop.local
    http:
      paths:
      - {path: /, pathType: Prefix, backend: {service: {name: shop, port: {name: https}}}}
YAML
exit 0

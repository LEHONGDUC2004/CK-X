#!/bin/bash
# Q2: shop served over plain HTTP; cert + key given in /opt/course/2.
kubectl delete namespace shop --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace shop >/dev/null
for _ in $(seq 1 30); do kubectl -n shop get serviceaccount default >/dev/null 2>&1 && break; sleep 1; done
rm -rf /opt/course/2; mkdir -p /opt/course/2
openssl req -x509 -nodes -newkey rsa:2048 -days 365 -subj "/CN=shop.secure.local" \
  -addext "subjectAltName=DNS:shop.secure.local" -keyout /opt/course/2/shop.key -out /opt/course/2/shop.crt >/dev/null 2>&1 || exit 1
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: shop, namespace: shop}
spec:
  replicas: 1
  selector: {matchLabels: {app: shop}}
  template:
    metadata: {labels: {app: shop}}
    spec:
      containers: [{name: web, image: nginx:1.27-alpine, ports: [{containerPort: 80}]}]
---
apiVersion: v1
kind: Service
metadata: {name: shop, namespace: shop}
spec:
  selector: {app: shop}
  ports: [{port: 80, targetPort: 80}]
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata: {name: shop, namespace: shop}
spec:
  ingressClassName: nginx
  rules:
  - host: shop.secure.local
    http:
      paths:
      - {path: /, pathType: Prefix, backend: {service: {name: shop, port: {number: 80}}}}
YAML
kubectl -n shop rollout status deploy/shop --timeout=120s >/dev/null 2>&1
exit 0

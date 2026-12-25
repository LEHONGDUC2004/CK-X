#!/bin/bash
# Q2: web Deployment/Service, certificate files in /opt/course/2, no TLS Secret and no Ingress
mkdir -p /opt/course/2
openssl req -x509 -nodes -newkey rsa:2048 -days 365 -subj "/CN=web.k8s.local" \
  -addext "subjectAltName=DNS:web.k8s.local" \
  -keyout /opt/course/2/web.k8s.local.key -out /opt/course/2/web.k8s.local.crt >/dev/null 2>&1
chown -R candidate: /opt/course/2 2>/dev/null || true
kubectl delete namespace secure-web --ignore-not-found --wait=true >/dev/null 2>&1
# the controller does not redirect on its own here, so the Ingress has to ask for it
kubectl -n ingress-nginx patch configmap ingress-nginx-controller --type=merge -p '{"data":{"ssl-redirect":"false"}}' >/dev/null || exit 1
kubectl create namespace secure-web >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: web, namespace: secure-web}
spec:
  replicas: 1
  selector: {matchLabels: {app: web}}
  template:
    metadata: {labels: {app: web}}
    spec:
      terminationGracePeriodSeconds: 2
      containers: [{name: nginx, image: "nginx:1.27-alpine", ports: [{containerPort: 80}]}]
---
apiVersion: v1
kind: Service
metadata: {name: web, namespace: secure-web}
spec:
  selector: {app: web}
  ports: [{port: 80}]
YAML
kubectl -n secure-web rollout status deploy/web --timeout=120s >/dev/null 2>&1
exit 0

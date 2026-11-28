#!/bin/bash
# Q3: two Services, an IngressClass without controller, a certificate on disk.
kubectl delete namespace shop3 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace shop3 >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: networking.k8s.io/v1
kind: IngressClass
metadata: {name: nginx}
spec: {controller: k8s.io/ingress-nginx}
YAML
kubectl -n shop3 create deployment web --image=nginx:1.25-alpine >/dev/null; kubectl -n shop3 expose deploy web --port=80 >/dev/null
kubectl -n shop3 create deployment api --image=nginx:1.25-alpine >/dev/null; kubectl -n shop3 expose deploy api --port=8080 --target-port=80 >/dev/null
rm -rf /opt/course/3 && mkdir -p /opt/course/3
openssl req -x509 -nodes -newkey rsa:2048 -days 365 -subj "/CN=shop.example.com" -keyout /opt/course/3/tls.key -out /opt/course/3/tls.crt >/dev/null 2>&1
exit 0

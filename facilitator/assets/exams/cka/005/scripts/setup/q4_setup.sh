#!/bin/bash
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
retry kubectl apply --server-side -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.7.0/standard-install.yaml >/dev/null
kubectl wait --for=condition=Established crd/gateways.gateway.networking.k8s.io crd/httproutes.gateway.networking.k8s.io --timeout=60s >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: gateway.networking.k8s.io/v1
kind: GatewayClass
metadata: {name: nginx}
spec: {controllerName: gateway.nginx.org/nginx-gateway-controller}
YAML
kubectl delete namespace gw4 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace gw4 >/dev/null
kubectl -n gw4 create deployment web --image=nginx:1.25-alpine >/dev/null; kubectl -n gw4 expose deploy web --port=80 >/dev/null
t=$(mktemp -d); openssl req -x509 -nodes -newkey rsa:2048 -days 365 -subj "/CN=secure.example.com" -keyout $t/k -out $t/c >/dev/null 2>&1
kubectl -n gw4 create secret tls web-tls --cert=$t/c --key=$t/k >/dev/null; rm -rf $t
exit 0

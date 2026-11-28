#!/bin/bash
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
retry kubectl apply --server-side -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.7.0/standard-install.yaml >/dev/null
kubectl wait --for=condition=Established crd/gateways.gateway.networking.k8s.io crd/httproutes.gateway.networking.k8s.io --timeout=60s >/dev/null
kubectl delete namespace gw6 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace gw6 >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: gateway.networking.k8s.io/v1
kind: GatewayClass
metadata: {name: nginx}
spec: {controllerName: gateway.nginx.org/nginx-gateway-controller}
---
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata: {name: api-gw, namespace: gw6}
spec:
  gatewayClassName: nginx
  listeners: [{name: http, protocol: HTTP, port: 80, hostname: api.example.com}]
YAML
for v in api-v1 api-v2; do kubectl -n gw6 create deployment $v --image=nginx:1.25-alpine >/dev/null; kubectl -n gw6 expose deploy $v --port=80 >/dev/null; done
exit 0

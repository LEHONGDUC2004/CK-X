#!/bin/bash
# Q8: Gateway API CRDs, a GatewayClass without controller, two backends.
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
retry kubectl apply --server-side -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.7.0/standard-install.yaml >/dev/null
kubectl wait --for=condition=Established crd/gateways.gateway.networking.k8s.io crd/httproutes.gateway.networking.k8s.io --timeout=60s >/dev/null
kubectl delete namespace web8 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace web8 >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: gateway.networking.k8s.io/v1
kind: GatewayClass
metadata: {name: nginx}
spec:
  controllerName: gateway.nginx.org/nginx-gateway-controller
YAML
for v in app-v1 app-v2; do
    kubectl -n web8 create deployment $v --image=nginx:1.25-alpine >/dev/null
    kubectl -n web8 expose deployment $v --port=80 >/dev/null
done
exit 0

#!/bin/bash
# Q3: two IngressClasses, internal is marked default.
kubectl delete namespace ing3 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace ing3 >/dev/null
kubectl delete ingressclass nginx internal --ignore-not-found >/dev/null 2>&1
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: networking.k8s.io/v1
kind: IngressClass
metadata: {name: nginx}
spec: {controller: k8s.io/ingress-nginx}
---
apiVersion: networking.k8s.io/v1
kind: IngressClass
metadata:
  name: internal
  annotations: {ingressclass.kubernetes.io/is-default-class: "true"}
spec: {controller: example.com/internal-ingress}
YAML
for s in docs status fallback; do kubectl -n ing3 create deployment $s --image=nginx:1.25-alpine >/dev/null; kubectl -n ing3 expose deploy $s --port=80 >/dev/null; done
exit 0

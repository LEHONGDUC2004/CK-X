#!/bin/bash
kubectl delete namespace apps12 monitoring12 other12 --ignore-not-found --wait=true >/dev/null 2>&1
for ns in apps12 monitoring12 other12; do kubectl create namespace $ns >/dev/null; done
for _n in apps12 monitoring12 other12; do for _ in $(seq 1 30); do kubectl -n $_n get serviceaccount default >/dev/null 2>&1 && break; sleep 1; done; done  # ckx-wait-sa: bare Pods need the default ServiceAccount
kubectl label namespace monitoring12 purpose=monitoring >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata: {name: api-conf, namespace: apps12}
data:
  default.conf: |
    server { listen 80; location / { return 200 "api-ok\n"; } }
    server { listen 9100; location / { return 200 "metrics-ok\n"; } }
---
apiVersion: v1
kind: Pod
metadata: {name: api, namespace: apps12, labels: {app: api}}
spec:
  containers: [{name: api, image: nginx:1.25-alpine, volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]}]
  volumes: [{name: conf, configMap: {name: api-conf}}]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: default-deny, namespace: apps12}
spec: {podSelector: {}, policyTypes: [Ingress]}
YAML
for ns in monitoring12 other12; do kubectl -n $ns run client --image=curlimages/curl:8.11.0 --command -- sh -c 'while true; do sleep 3600; done' >/dev/null; done
kubectl -n apps12 wait --for=condition=Ready pod/api --timeout=120s >/dev/null 2>&1
kubectl -n monitoring12 wait --for=condition=Ready pod/client --timeout=120s >/dev/null 2>&1
kubectl -n other12 wait --for=condition=Ready pod/client --timeout=120s >/dev/null 2>&1
exit 0

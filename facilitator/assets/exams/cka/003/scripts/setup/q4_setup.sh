#!/bin/bash
kubectl delete namespace kv4 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace kv4 >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata: {name: cache-conf, namespace: kv4}
data:
  default.conf: |
    server { listen 6379; location / { return 200 "cache-ok\n"; } }
YAML
exit 0

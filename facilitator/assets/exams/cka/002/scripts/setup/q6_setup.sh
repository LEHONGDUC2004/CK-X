#!/bin/bash
# Q6: kube-proxy crashes on an invalid proxy mode; a Service created afterwards gets no rules.
cfg() { kubectl -n kube-system get configmap kube-proxy -o json | jq --arg m "$1" '.data["config.conf"] |= sub("\nmode: [^\n]*"; "\nmode: " + $m)' | kubectl apply -f - >/dev/null 2>&1; }
cfg '"iptables"'
kubectl -n kube-system rollout restart ds/kube-proxy >/dev/null; kubectl -n kube-system rollout status ds/kube-proxy --timeout=120s >/dev/null 2>&1
kubectl delete namespace orders6 --ignore-not-found --wait=true >/dev/null 2>&1
cfg '"ipvs-strict"'
# Delete every Pod: a rollout restart replaces one Pod at a time and stops at the first crash, leaving working kube-proxies.
kubectl -n kube-system delete pod -l k8s-app=kube-proxy --wait=false >/dev/null
sleep 15
kubectl create namespace orders6 >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata: {name: orders-conf, namespace: orders6}
data:
  default.conf: |
    server { listen 80; location / { return 200 "orders-ok\n"; } }
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: orders, namespace: orders6}
spec:
  replicas: 2
  selector: {matchLabels: {app: orders}}
  template:
    metadata: {labels: {app: orders}}
    spec:
      containers: [{name: web, image: nginx:1.25-alpine, volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]}]
      volumes: [{name: conf, configMap: {name: orders-conf}}]
---
apiVersion: v1
kind: Service
metadata: {name: orders, namespace: orders6}
spec:
  selector: {app: orders}
  ports: [{port: 80}]
YAML
exit 0

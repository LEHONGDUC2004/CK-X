#!/bin/bash
# Q3: client in pay, ledger (nginx on 8080) in bank, another server in other.
kubectl delete namespace pay bank other --ignore-not-found --wait=true >/dev/null 2>&1
for ns in pay bank other; do kubectl create namespace $ns >/dev/null; done
for _n in pay bank other; do for _ in $(seq 1 30); do kubectl -n $_n get serviceaccount default >/dev/null 2>&1 && break; sleep 1; done; done  # ckx-wait-sa: bare Pods need the default ServiceAccount
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata: {name: ledger-conf, namespace: bank}
data:
  default.conf: |
    server { listen 8080; location / { return 200 "ledger-ok\n"; } }
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: ledger, namespace: bank}
spec:
  replicas: 1
  selector: {matchLabels: {app: ledger}}
  template:
    metadata: {labels: {app: ledger}}
    spec:
      containers:
      - {name: ledger, image: nginx:1.25-alpine, ports: [{containerPort: 8080}], volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]}
      volumes: [{name: conf, configMap: {name: ledger-conf}}]
---
apiVersion: v1
kind: Service
metadata: {name: ledger, namespace: bank}
spec:
  selector: {app: ledger}
  ports: [{port: 80, targetPort: 8080}]
---
apiVersion: v1
kind: Pod
metadata: {name: checkout, namespace: pay, labels: {app: checkout}}
spec:
  nodeSelector: {kubernetes.io/hostname: cluster1-worker}  # Q1 drains cluster1-worker2
  containers: [{name: checkout, image: curlimages/curl:8.11.0, command: ["sh", "-c", "while true; do sleep 3600; done"]}]
---
apiVersion: v1
kind: Pod
metadata: {name: ext, namespace: other, labels: {app: ext}}
spec:
  nodeSelector: {kubernetes.io/hostname: cluster1-worker}
  containers: [{name: ext, image: nginx:1.25-alpine}]
YAML
kubectl -n pay wait --for=condition=Ready pod/checkout --timeout=120s >/dev/null 2>&1
exit 0

#!/bin/bash
# Q1: api pods in team-a open to everyone (allow-all policy); namespaces for the allowed / blocked sources.
for n in team-a frontend-ns other; do kubectl delete namespace $n --ignore-not-found --wait=true >/dev/null 2>&1; done
kubectl create namespace team-a >/dev/null
kubectl create namespace frontend-ns >/dev/null
kubectl label namespace frontend-ns team=frontend >/dev/null
kubectl create namespace other >/dev/null
kubectl label namespace other team=other >/dev/null
for n in team-a frontend-ns other; do for _ in $(seq 1 30); do kubectl -n $n get serviceaccount default >/dev/null 2>&1 && break; sleep 1; done; done
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: api, namespace: team-a}
spec:
  replicas: 1
  selector: {matchLabels: {app: api}}
  template:
    metadata: {labels: {app: api, role: api}}
    spec:
      containers:
      - name: api
        image: busybox:1.37
        command: ["sh", "-c", "mkdir -p /www; echo api-ok > /www/index.html; httpd -p 9090 -h /www; exec httpd -f -p 8080 -h /www"]
---
apiVersion: v1
kind: Service
metadata: {name: api, namespace: team-a}
spec:
  selector: {app: api}
  ports: [{port: 8080, targetPort: 8080}]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: allow-all, namespace: team-a}
spec:
  podSelector: {matchLabels: {role: api}}
  policyTypes: [Ingress]
  ingress: [{}]
YAML
kubectl -n team-a rollout status deploy/api --timeout=120s >/dev/null 2>&1
exit 0

#!/bin/bash
# Q18: targetPort name mismatch, namespace label mismatch, egress without DNS.
kubectl delete namespace edge core --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace edge >/dev/null
kubectl create namespace core >/dev/null
kubectl label namespace edge team=frontdoor >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata: {name: api-conf, namespace: core}
data:
  default.conf: |
    server { listen 8080; location / { return 200 "core-api-ok\n"; } }
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: api, namespace: core}
spec:
  replicas: 1
  selector:
    matchLabels: {app: api}
  template:
    metadata:
      labels: {app: api}
    spec:
      containers:
      - name: api
        image: nginx:1.25-alpine
        ports: [{name: web, containerPort: 8080}]
        volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]
      volumes: [{name: conf, configMap: {name: api-conf}}]
---
apiVersion: v1
kind: Pod
metadata: {name: other, namespace: core, labels: {app: other}}
spec:
  containers:
  - name: other
    image: nginx:1.25-alpine
    ports: [{containerPort: 8080}]
    volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]
  volumes: [{name: conf, configMap: {name: api-conf}}]
---
apiVersion: v1
kind: Service
metadata: {name: api, namespace: core}
spec:
  selector: {app: api}
  ports: [{port: 80, targetPort: http}]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: api-ingress, namespace: core}
spec:
  podSelector: {matchLabels: {app: api}}
  policyTypes: [Ingress]
  ingress:
  - from:
    - namespaceSelector: {matchLabels: {team: edge}}
    ports: [{protocol: TCP, port: 8080}]
---
apiVersion: v1
kind: Pod
metadata: {name: client, namespace: edge, labels: {app: client}}
spec:
  containers:
  - name: client
    image: curlimages/curl:8.11.0
    command: ["sh", "-c", "while true; do sleep 3600; done"]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: client-egress, namespace: edge}
spec:
  podSelector: {matchLabels: {app: client}}
  policyTypes: [Egress]
  egress:
  - to:
    - namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: core}}
      podSelector: {matchLabels: {app: api}}
    ports: [{protocol: TCP, port: 8080}]
YAML
kubectl -n edge wait --for=condition=Ready pod/client --timeout=90s >/dev/null 2>&1
kubectl -n core wait --for=condition=Ready pod/other --timeout=90s >/dev/null 2>&1
exit 0

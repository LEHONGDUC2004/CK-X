#!/bin/bash
# Q18: egress on the Service port instead of the Pod port, AND rule on a label ui does not have, DNS rule on a namespace label that does not exist.
kubectl delete namespace web18 data18 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace web18 >/dev/null
kubectl create namespace data18 >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata: {name: store-conf, namespace: data18}
data:
  default.conf: |
    server { listen 8080; location / { return 200 "store-ok\n"; } }
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: store, namespace: data18}
spec:
  replicas: 1
  selector:
    matchLabels: {app: store}
  template:
    metadata:
      labels: {app: store}
    spec:
      containers:
      - name: store
        image: nginx:1.25-alpine
        ports: [{containerPort: 8080}]
        volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]
      volumes: [{name: conf, configMap: {name: store-conf}}]
---
apiVersion: v1
kind: Service
metadata: {name: store, namespace: data18}
spec:
  selector: {app: store}
  ports: [{port: 80, targetPort: 8080}]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: store-ingress, namespace: data18}
spec:
  podSelector: {matchLabels: {app: store}}
  policyTypes: [Ingress]
  ingress:
  - from:
    - namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: web18}}
      podSelector: {matchLabels: {role: ui}}
    ports: [{protocol: TCP, port: 8080}]
---
apiVersion: v1
kind: Pod
metadata: {name: ui, namespace: web18, labels: {app: ui}}
spec:
  containers:
  - name: ui
    image: curlimages/curl:8.11.0
    command: ["sh", "-c", "while true; do sleep 3600; done"]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: ui-egress, namespace: web18}
spec:
  podSelector: {matchLabels: {app: ui}}
  policyTypes: [Egress]
  egress:
  - to:
    - namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: data18}}
      podSelector: {matchLabels: {app: store}}
    ports: [{protocol: TCP, port: 80}]
  - to:
    - namespaceSelector: {matchLabels: {name: kube-system}}
    ports: [{protocol: UDP, port: 53}, {protocol: TCP, port: 53}]
YAML
kubectl -n web18 wait --for=condition=Ready pod/ui --timeout=90s >/dev/null 2>&1
exit 0

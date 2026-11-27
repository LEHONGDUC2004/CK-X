#!/bin/bash
# Q17: default-deny namespace; frontend may call api, api may reach db. api-policy is missing.
kubectl delete namespace netpol --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace netpol >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata: {name: api-conf, namespace: netpol}
data:
  default.conf: |
    server { listen 8080; location / { return 200 "api-ok\n"; } }
---
apiVersion: v1
kind: Pod
metadata: {name: frontend, namespace: netpol, labels: {app: frontend}}
spec:
  containers:
  - name: frontend
    image: busybox:1.36
    command: ["sleep", "1d"]
---
apiVersion: v1
kind: Pod
metadata: {name: api, namespace: netpol, labels: {app: api}}
spec:
  containers:
  - name: api
    image: nginx:1.25-alpine
    ports: [{containerPort: 8080}]
    volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]
  volumes:
  - name: conf
    configMap: {name: api-conf}
---
apiVersion: v1
kind: Pod
metadata: {name: db, namespace: netpol, labels: {app: db}}
spec:
  containers:
  - name: db
    image: postgres:16-alpine
    env: [{name: POSTGRES_PASSWORD, value: ckx}]
    ports: [{containerPort: 5432}]
---
apiVersion: v1
kind: Service
metadata: {name: api, namespace: netpol}
spec:
  selector: {app: api}
  ports: [{port: 8080, targetPort: 8080}]
---
apiVersion: v1
kind: Service
metadata: {name: db, namespace: netpol}
spec:
  selector: {app: db}
  ports: [{port: 5432, targetPort: 5432}]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: default-deny, namespace: netpol}
spec:
  podSelector: {}
  policyTypes: [Ingress, Egress]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: allow-frontend-egress, namespace: netpol}
spec:
  podSelector: {matchLabels: {app: frontend}}
  policyTypes: [Egress]
  egress: [{}]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: allow-db-from-api, namespace: netpol}
spec:
  podSelector: {matchLabels: {app: db}}
  policyTypes: [Ingress]
  ingress:
  - from: [{podSelector: {matchLabels: {app: api}}}]
    ports: [{protocol: TCP, port: 5432}]
YAML
exit 0

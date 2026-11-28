#!/bin/bash
# Q16: three faults: api Service selector, frontend Service targetPort, NetworkPolicy label.
kubectl delete namespace storefront --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace storefront >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata: {name: frontend-conf, namespace: storefront}
data:
  default.conf: |
    server {
      listen 80;
      location = / { return 200 "frontend-ok\n"; }
      location /api/ { proxy_pass http://api.storefront.svc.cluster.local:8080/; }
    }
---
apiVersion: v1
kind: ConfigMap
metadata: {name: api-conf, namespace: storefront}
data:
  default.conf: |
    server { listen 8080; location /items { return 200 "items-ok\n"; } }
---
apiVersion: v1
kind: Service
metadata: {name: api, namespace: storefront}
spec:
  selector: {app: api-server}
  ports: [{port: 8080, targetPort: 8080}]
---
apiVersion: v1
kind: Service
metadata: {name: frontend, namespace: storefront}
spec:
  selector: {app: frontend}
  ports: [{port: 80, targetPort: 8080}]
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: api, namespace: storefront}
spec:
  replicas: 2
  selector:
    matchLabels: {app: api}
  template:
    metadata:
      labels: {app: api}
    spec:
      containers:
      - name: api
        image: nginx:1.25-alpine
        ports: [{containerPort: 8080}]
        volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]
      volumes: [{name: conf, configMap: {name: api-conf}}]
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: frontend, namespace: storefront}
spec:
  replicas: 2
  selector:
    matchLabels: {app: frontend}
  template:
    metadata:
      labels: {app: frontend, tier: web}
    spec:
      containers:
      - name: frontend
        image: nginx:1.25-alpine
        ports: [{containerPort: 80}]
        volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]
      volumes: [{name: conf, configMap: {name: frontend-conf}}]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: api-allow, namespace: storefront}
spec:
  podSelector: {matchLabels: {app: api}}
  policyTypes: [Ingress]
  ingress:
  - from:
    - podSelector: {matchLabels: {role: frontend}}
    ports: [{protocol: TCP, port: 8080}]
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata: {name: storefront, namespace: storefront}
spec:
  ingressClassName: traefik
  rules:
  - host: shop.local
    http:
      paths:
      - {path: /, pathType: Prefix, backend: {service: {name: frontend, port: {number: 80}}}}
YAML
exit 0

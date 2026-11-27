#!/bin/bash
# Q17: metrics-api in team-a; scrapers in monitoring and team-b; an intruder in monitoring.
kubectl delete namespace team-a team-b monitoring --ignore-not-found --wait=true >/dev/null 2>&1
for ns in team-a team-b monitoring; do kubectl create namespace $ns >/dev/null; done
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata: {name: metrics-conf, namespace: team-a}
data:
  default.conf: |
    server { listen 9090; location / { return 200 "metrics-ok\n"; } }
---
apiVersion: v1
kind: Pod
metadata: {name: metrics-api, namespace: team-a, labels: {app: metrics-api}}
spec:
  containers:
  - name: api
    image: nginx:1.25-alpine
    ports: [{containerPort: 9090}]
    volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]
  volumes:
  - name: conf
    configMap: {name: metrics-conf}
---
apiVersion: v1
kind: Service
metadata: {name: metrics-api, namespace: team-a}
spec:
  selector: {app: metrics-api}
  ports: [{port: 9090, targetPort: 9090}]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: default-deny-ingress, namespace: team-a}
spec:
  podSelector: {}
  policyTypes: [Ingress]
---
apiVersion: v1
kind: Pod
metadata: {name: scraper, namespace: monitoring, labels: {role: scraper}}
spec:
  containers: [{name: scraper, image: busybox:1.36, command: ["sleep", "1d"]}]
---
apiVersion: v1
kind: Pod
metadata: {name: intruder, namespace: monitoring, labels: {role: debug}}
spec:
  containers: [{name: intruder, image: busybox:1.36, command: ["sleep", "1d"]}]
---
apiVersion: v1
kind: Pod
metadata: {name: scraper, namespace: team-b, labels: {role: scraper}}
spec:
  containers: [{name: scraper, image: busybox:1.36, command: ["sleep", "1d"]}]
YAML
exit 0

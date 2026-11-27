#!/bin/bash
# Q17: client in frontend may only talk to api in backend; frontend denies all egress.
kubectl delete namespace frontend backend --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace frontend >/dev/null; kubectl create namespace backend >/dev/null
for n in api admin; do
kubectl apply -f - >/dev/null <<YAML
apiVersion: v1
kind: ConfigMap
metadata: {name: $n-conf, namespace: backend}
data:
  default.conf: |
    server { listen 8080; location / { return 200 "$n-ok\n"; } }
---
apiVersion: v1
kind: Pod
metadata: {name: $n, namespace: backend, labels: {app: $n}}
spec:
  containers:
  - name: $n
    image: nginx:1.25-alpine
    ports: [{containerPort: 8080}]
    volumeMounts: [{name: conf, mountPath: /etc/nginx/conf.d}]
  volumes:
  - name: conf
    configMap: {name: $n-conf}
---
apiVersion: v1
kind: Service
metadata: {name: $n, namespace: backend}
spec:
  selector: {app: $n}
  ports: [{port: 8080, targetPort: 8080}]
YAML
done
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: Pod
metadata: {name: client, namespace: frontend, labels: {app: client}}
spec:
  containers: [{name: client, image: busybox:1.36, command: ["sleep", "1d"]}]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: default-deny-egress, namespace: frontend}
spec:
  podSelector: {}
  policyTypes: [Egress]
YAML
exit 0

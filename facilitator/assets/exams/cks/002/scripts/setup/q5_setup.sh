#!/bin/bash
# Q5: namespace enforcing restricted, Deployment violating it (hostPath, root, no seccomp)
kubectl delete namespace restricted-ns --ignore-not-found --wait=true >/dev/null 2>&1
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: Namespace
metadata:
  name: restricted-ns
  labels:
    pod-security.kubernetes.io/enforce: restricted
    pod-security.kubernetes.io/enforce-version: latest
YAML
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: pss-app, namespace: restricted-ns}
spec:
  replicas: 2
  selector: {matchLabels: {app: pss-app}}
  template:
    metadata: {labels: {app: pss-app}}
    spec:
      terminationGracePeriodSeconds: 2
      containers:
      - name: web
        image: nginxinc/nginx-unprivileged:1.27-alpine
        ports: [{containerPort: 8080}]
        volumeMounts:
        - {name: logs, mountPath: /var/log/nginx}
      volumes:
      - name: logs
        hostPath: {path: /var/log/pss-app, type: DirectoryOrCreate}
YAML
exit 0

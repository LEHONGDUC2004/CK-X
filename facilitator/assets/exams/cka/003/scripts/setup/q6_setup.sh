#!/bin/bash
kubectl delete namespace stats6 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace stats6 >/dev/null
rm -rf /opt/course/6 && mkdir -p /opt/course/6/base /var/lib/ckx
cat > /opt/course/6/base/stats.yaml <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: stats}
spec:
  replicas: 1
  selector: {matchLabels: {app: stats}}
  template:
    metadata: {labels: {app: stats}}
    spec:
      containers: [{name: stats, image: nginx:1.25-alpine}]
---
apiVersion: v1
kind: Service
metadata: {name: stats}
spec:
  selector: {app: stats}
  ports: [{port: 80}]
---
apiVersion: v1
kind: ConfigMap
metadata: {name: stats-config}
data: {interval: "30s"}
YAML
printf 'apiVersion: kustomize.config.k8s.io/v1beta1\nkind: Kustomization\nresources:\n- stats.yaml\n' > /opt/course/6/base/kustomization.yaml
(cd /opt/course/6/base && sha256sum stats.yaml kustomization.yaml) > /var/lib/ckx/q6-base.sha
exit 0

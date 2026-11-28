#!/bin/bash
# Q5: base with a configMapGenerator and an env variable DEBUG.
kubectl delete namespace web-prod --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace web-prod >/dev/null
rm -rf /opt/course/5 && mkdir -p /opt/course/5/base /var/lib/ckx
cat > /opt/course/5/base/deployment.yaml <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  replicas: 1
  selector:
    matchLabels: {app: web}
  template:
    metadata:
      labels: {app: web}
    spec:
      containers:
      - name: web
        image: nginx:1.25-alpine
        envFrom:
        - configMapRef: {name: web-config}
        env:
        - {name: DEBUG, value: "true"}
        - {name: TEAM, value: shop}
YAML
cat > /opt/course/5/base/kustomization.yaml <<'YAML'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- deployment.yaml
configMapGenerator:
- name: web-config
  literals:
  - LOG_LEVEL=info
  - REGION=eu
YAML
(cd /opt/course/5/base && sha256sum deployment.yaml kustomization.yaml) > /var/lib/ckx/q5-base.sha
exit 0

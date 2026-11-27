#!/bin/bash
# Q8: kustomize base + prod overlay; candidate edits only the overlay and applies it.
kubectl delete namespace inv-prod --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace inv-prod >/dev/null
rm -rf /opt/course/8 && mkdir -p /opt/course/8/base /opt/course/8/overlays/prod /var/lib/ckx
cat > /opt/course/8/base/kustomization.yaml <<'YAML'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- deployment.yaml
- service.yaml
YAML
cat > /opt/course/8/base/deployment.yaml <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: inventory
  labels:
    app: inventory
spec:
  replicas: 1
  selector:
    matchLabels:
      app: inventory
  template:
    metadata:
      labels:
        app: inventory
    spec:
      containers:
      - name: inventory
        image: nginx:1.25-alpine
        ports:
        - containerPort: 80
YAML
cat > /opt/course/8/base/service.yaml <<'YAML'
apiVersion: v1
kind: Service
metadata:
  name: inventory
  labels:
    app: inventory
spec:
  selector:
    app: inventory
  ports:
  - port: 80
    targetPort: 80
YAML
cat > /opt/course/8/overlays/prod/kustomization.yaml <<'YAML'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: inv-prod
resources:
- ../../base
YAML
sha256sum /opt/course/8/base/*.yaml > /var/lib/ckx/q8-base.sha256
exit 0

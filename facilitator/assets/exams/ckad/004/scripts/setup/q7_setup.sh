#!/bin/bash
# Q7: Kustomize base for catalog; the base checksum is kept outside /opt/course.
kubectl delete namespace catalog-prod --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace catalog-prod >/dev/null
rm -rf /opt/course/7 && mkdir -p /opt/course/7/base /var/lib/ckx
cat > /opt/course/7/base/deployment.yaml <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: catalog
  labels: {app: catalog}
spec:
  replicas: 1
  selector:
    matchLabels: {app: catalog}
  template:
    metadata:
      labels: {app: catalog}
    spec:
      containers:
      - name: catalog
        image: nginx:1.25-alpine
        ports: [{containerPort: 80}]
YAML
cat > /opt/course/7/base/service.yaml <<'YAML'
apiVersion: v1
kind: Service
metadata: {name: catalog}
spec:
  selector: {app: catalog}
  ports: [{port: 80, targetPort: 80}]
YAML
cat > /opt/course/7/base/kustomization.yaml <<'YAML'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- deployment.yaml
- service.yaml
YAML
(cd /opt/course/7/base && sha256sum deployment.yaml service.yaml kustomization.yaml) > /var/lib/ckx/q7-base.sha
exit 0

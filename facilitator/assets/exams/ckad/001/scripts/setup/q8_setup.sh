#!/bin/bash
# Q8: kustomize base; candidate writes the staging overlay with a prefix and a generated ConfigMap.
kubectl delete namespace notes-stg --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace notes-stg >/dev/null
rm -rf /opt/course/8 && mkdir -p /opt/course/8/base /opt/course/8/staging /var/lib/ckx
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
  name: notes
spec:
  replicas: 1
  selector:
    matchLabels:
      app: notes
  template:
    metadata:
      labels:
        app: notes
    spec:
      containers:
      - name: notes
        image: nginx:1.25-alpine
        envFrom:
        - configMapRef:
            name: notes-env
            optional: true
YAML
cat > /opt/course/8/base/service.yaml <<'YAML'
apiVersion: v1
kind: Service
metadata:
  name: notes
spec:
  selector:
    app: notes
  ports:
  - port: 80
YAML
echo 'LOG_LEVEL=debug' > /opt/course/8/staging/app.env
sha256sum /opt/course/8/base/*.yaml > /var/lib/ckx/q8-base.sha256
exit 0

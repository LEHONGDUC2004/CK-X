#!/bin/bash
# Q17: overlay builds, but replicas name, image name and envs-vs-files are wrong.
kubectl delete namespace ledger-prod --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace ledger-prod >/dev/null
rm -rf /opt/course/17 && mkdir -p /opt/course/17/base /opt/course/17/overlays/prod /var/lib/ckx
cat > /opt/course/17/base/deployment.yaml <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ledger
spec:
  replicas: 1
  selector:
    matchLabels: {app: ledger}
  template:
    metadata:
      labels: {app: ledger}
    spec:
      containers:
      - name: ledger
        image: nginx:1.25-alpine
        volumeMounts: [{name: config, mountPath: /etc/ledger}]
      volumes:
      - name: config
        configMap:
          name: ledger-config
          items: [{key: app.properties, path: app.properties}]
YAML
cat > /opt/course/17/base/kustomization.yaml <<'YAML'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- deployment.yaml
YAML
cat > /opt/course/17/overlays/prod/kustomization.yaml <<'YAML'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: ledger-prod
resources:
- ../../base
replicas:
- name: ledger-app
  count: 3
images:
- name: nginx:1.25-alpine
  newTag: 1.26-alpine
configMapGenerator:
- name: ledger-config
  envs:
  - app.properties
YAML
printf 'db.pool=10\ncache.ttl=60\n' > /opt/course/17/overlays/prod/app.properties
(cd /opt/course/17/base && sha256sum deployment.yaml kustomization.yaml) > /var/lib/ckx/q17-base.sha
exit 0

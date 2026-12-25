#!/bin/bash
# Q15: Helm release exporter. Revision 1 works (3 replicas, level debug); revision 2 changed the level and has an image tag that does not exist.
kubectl delete namespace metrics15 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace metrics15 >/dev/null
C=/opt/course/15/exporter
rm -rf /opt/course/15 && mkdir -p $C/templates
cat > $C/Chart.yaml <<'YAML'
apiVersion: v2
name: exporter
description: Metrics exporter for cluster2
type: application
version: 1.4.0
appVersion: "1.25"
YAML
cat > $C/values.yaml <<'YAML'
replicaCount: 1
image:
  repository: nginx
  tag: 1.25-alpine
config:
  interval: 60s
  level: info
YAML
cat > $C/templates/deployment.yaml <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ .Release.Name }}
  labels: {app: {{ .Release.Name }}}
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels: {app: {{ .Release.Name }}}
  template:
    metadata:
      labels: {app: {{ .Release.Name }}}
    spec:
      containers:
      - name: exporter
        image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
        env:
        - {name: INTERVAL, value: {{ .Values.config.interval | quote }}}
        - {name: LEVEL, value: {{ .Values.config.level | quote }}}
YAML
find $C -type f -exec md5sum {} + | sort -k2 > /opt/course/15/.chart.md5
helm install exporter $C -n metrics15 --set replicaCount=3 --set config.level=debug --wait --timeout 180s >/dev/null || exit 1
helm upgrade exporter $C -n metrics15 --reuse-values --set image.tag=1.25-alpin --set config.level=trace >/dev/null || exit 1
exit 0

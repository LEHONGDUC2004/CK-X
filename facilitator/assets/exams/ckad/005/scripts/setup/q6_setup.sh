#!/bin/bash
# Q6: local chart with three faults: values.yaml indentation, removed Deployment API, template reads .Values.replicas (values has replicaCount).
helm uninstall color -n colors >/dev/null 2>&1
kubectl delete namespace colors --ignore-not-found --wait=true >/dev/null 2>&1
C=/opt/course/6/webapp
rm -rf /opt/course/6 && mkdir -p $C/templates
cat > $C/Chart.yaml <<'EOF'
apiVersion: v2
name: webapp
description: Color web application
type: application
version: 0.3.0
appVersion: "1.25-alpine"
EOF
cat > $C/values.yaml <<'EOF'
replicaCount: 1

image:
  repository: nginx
  # empty tag: the chart's appVersion is used
 tag: ""
  pullPolicy: IfNotPresent

service:
  type: ClusterIP
  port: 80
EOF
cat > $C/templates/deployment.yaml <<'EOF'
apiVersion: apps/v1beta2
kind: Deployment
metadata:
  name: {{ .Release.Name }}-webapp
  labels:
    app.kubernetes.io/name: webapp
    app.kubernetes.io/instance: {{ .Release.Name }}
spec:
  replicas: {{ .Values.replicas }}
  selector:
    matchLabels:
      app.kubernetes.io/name: webapp
      app.kubernetes.io/instance: {{ .Release.Name }}
  template:
    metadata:
      labels:
        app.kubernetes.io/name: webapp
        app.kubernetes.io/instance: {{ .Release.Name }}
    spec:
      containers:
      - name: webapp
        image: "{{ .Values.image.repository }}:{{ .Values.image.tag | default .Chart.AppVersion }}"
        imagePullPolicy: {{ .Values.image.pullPolicy }}
        ports:
        - name: http
          containerPort: 80
EOF
cat > $C/templates/service.yaml <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: {{ .Release.Name }}-webapp
  labels:
    app.kubernetes.io/name: webapp
    app.kubernetes.io/instance: {{ .Release.Name }}
spec:
  type: {{ .Values.service.type }}
  ports:
  - port: {{ .Values.service.port }}
    targetPort: http
    name: http
  selector:
    app.kubernetes.io/name: webapp
    app.kubernetes.io/instance: {{ .Release.Name }}
EOF
exit 0

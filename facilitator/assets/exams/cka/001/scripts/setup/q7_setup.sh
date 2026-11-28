#!/bin/bash
# Q7: local chart agent with a CRD in crds/ and a ConfigMap from config.level.
helm uninstall agent -n monitoring >/dev/null 2>&1
kubectl delete namespace monitoring --ignore-not-found --wait=true >/dev/null 2>&1
kubectl delete crd agents.monitoring.example.com --ignore-not-found >/dev/null 2>&1
kubectl create namespace monitoring >/dev/null
rm -rf /opt/course/7 && mkdir -p /opt/course/7 && cd /opt/course/7 || exit 1
helm create agent >/dev/null
sed -i -e 's/^version: .*/version: 0.1.0/' -e 's/^appVersion: .*/appVersion: "1.25-alpine"/' agent/Chart.yaml
printf '\nconfig:\n  level: info\n' >> agent/values.yaml
mkdir -p agent/crds
cat > agent/crds/agent-crd.yaml <<'YAML'
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata: {name: agents.monitoring.example.com}
spec:
  group: monitoring.example.com
  scope: Namespaced
  names: {kind: Agent, plural: agents, singular: agent}
  versions:
  - name: v1
    served: true
    storage: true
    schema:
      openAPIV3Schema:
        type: object
        properties:
          spec:
            type: object
            properties:
              interval: {type: string}
YAML
cat > agent/templates/config.yaml <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{ include "agent.fullname" . }}-config
data:
  level: {{ .Values.config.level | quote }}
YAML
exit 0

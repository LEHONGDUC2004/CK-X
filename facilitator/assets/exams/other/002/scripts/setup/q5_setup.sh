#!/bin/bash
# Setup environment for Question 5 - List Helm Releases

# Create necessary directories
mkdir -p /tmp/exam/q5

# A release outside the default namespace, from a local chart (no download)
chart=$(mktemp -d)
mkdir -p "$chart/templates"
printf 'apiVersion: v2\nname: ops-agent\nversion: 0.1.0\n' > "$chart/Chart.yaml"
printf 'apiVersion: v1\nkind: ConfigMap\nmetadata:\n  name: {{ .Release.Name }}\ndata:\n  role: agent\n' > "$chart/templates/configmap.yaml"
helm upgrade --install ops-agent "$chart" -n ops-tools --create-namespace
rm -rf "$chart"

echo "Environment setup complete for Question 5"
exit 0

#!/bin/bash
rm -rf /opt/course/6 && mkdir -p /opt/course/6
cat > /opt/course/6/staging.kubeconfig <<'YAML'
apiVersion: v1
kind: Config
clusters:
- name: staging
  cluster: {server: "https://staging.example.com:6443", insecure-skip-tls-verify: true}
users:
- name: ops
  user: {token: stg-0p5-t0k3n}
contexts:
- name: staging
  context: {cluster: staging, user: ops}
current-context: staging
YAML
exit 0

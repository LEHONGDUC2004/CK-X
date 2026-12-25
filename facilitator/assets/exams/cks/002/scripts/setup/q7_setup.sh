#!/bin/bash
# Q7: Deployment whose container holds SYS_ADMIN (so unshare/mount work); no seccomp profile on cluster1-worker
node-exec cluster1-worker <<'EOF'
mkdir -p /var/lib/kubelet/seccomp/profiles
rm -f /var/lib/kubelet/seccomp/profiles/*
rm -f /var/lib/kubelet/seccomp/*.json
EOF
kubectl delete namespace sandbox --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace sandbox >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: shell-box, namespace: sandbox}
spec:
  replicas: 1
  selector: {matchLabels: {app: shell-box}}
  template:
    metadata: {labels: {app: shell-box}}
    spec:
      terminationGracePeriodSeconds: 2
      containers:
      - name: shell
        image: busybox:1.37
        command: ["sleep", "infinity"]
        securityContext:
          capabilities: {add: ["SYS_ADMIN"]}
YAML
kubectl -n sandbox rollout status deploy/shell-box --timeout=120s >/dev/null 2>&1
exit 0

#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: restricted-ns
  labels:
    pod-security.kubernetes.io/enforce: restricted
    pod-security.kubernetes.io/enforce-version: latest
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: pss-app, namespace: restricted-ns}
spec:
  replicas: 2
  selector: {matchLabels: {app: pss-app}}
  template:
    metadata: {labels: {app: pss-app}}
    spec:
      containers:
      - name: web
        image: nginxinc/nginx-unprivileged:1.27-alpine
        ports: [{containerPort: 8080}]
        volumeMounts:
        - {name: logs, mountPath: /var/log/nginx}
      volumes:
      - name: logs
        hostPath: {path: /var/log/pss-app, type: DirectoryOrCreate}
EOF
exit 0

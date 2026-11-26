#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Namespace
metadata: {name: monitoring}
---
apiVersion: v1
kind: ServiceAccount
metadata: {name: stats-monitor-sa, namespace: monitoring}
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: stats-monitor, namespace: monitoring}
spec:
  replicas: 1
  selector: {matchLabels: {app: stats-monitor}}
  template:
    metadata: {labels: {app: stats-monitor}}
    spec:
      serviceAccountName: stats-monitor-sa
      containers:
      - name: monitor
        image: busybox:1.37
        command: ["sh", "-c", "while true; do sleep 30; done"]
EOF
exit 0

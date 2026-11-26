#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
kubectl create namespace priority --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'EOF'
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata: {name: low-priority}
value: 1000
description: batch jobs
---
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata: {name: medium-priority}
value: 450000
description: default for teams
---
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata: {name: user-critical}
value: 1000000
description: most important user workloads
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: busybox-logger, namespace: priority}
spec:
  replicas: 1
  selector:
    matchLabels: {app: busybox-logger}
  template:
    metadata:
      labels: {app: busybox-logger}
    spec:
      containers:
      - name: logger
        image: busybox:1.37
        command: ["sh", "-c", "while true; do echo logging; sleep 10; done"]
        resources:
          requests: {cpu: 10m, memory: 16Mi}
EOF
exit 0

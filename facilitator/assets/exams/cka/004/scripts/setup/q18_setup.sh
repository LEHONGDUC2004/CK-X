#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
kubectl create namespace cpu-stress --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata: {name: stress-a, namespace: cpu-stress, labels: {app: cpu-stress}}
spec:
  containers:
  - name: worker
    image: busybox:1.37
    command: ["sh", "-c", "while true; do sleep 1; done"]
    resources:
      requests: {cpu: 10m, memory: 8Mi}
      limits: {cpu: 100m, memory: 32Mi}
---
apiVersion: v1
kind: Pod
metadata: {name: stress-b, namespace: cpu-stress, labels: {app: cpu-stress}}
spec:
  containers:
  - name: worker
    image: busybox:1.37
    command: ["sh", "-c", "while true; do :; done"]
    resources:
      requests: {cpu: 10m, memory: 8Mi}
      limits: {cpu: 300m, memory: 32Mi}
---
apiVersion: v1
kind: Pod
metadata: {name: stress-c, namespace: cpu-stress, labels: {app: cpu-stress}}
spec:
  containers:
  - name: worker
    image: busybox:1.37
    command: ["sh", "-c", "while true; do :; done"]
    resources:
      requests: {cpu: 10m, memory: 8Mi}
      limits: {cpu: 80m, memory: 32Mi}
EOF
rm -f /home/candidate/high-cpu-pod.txt
exit 0

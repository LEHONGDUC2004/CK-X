#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
kubectl create namespace alpine --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata: {name: alpine, namespace: alpine}
spec:
  replicas: 1
  selector: {matchLabels: {app: alpine}}
  template:
    metadata: {labels: {app: alpine}}
    spec:
      containers:
      - {name: alpine-a, image: "alpine:3.19", command: ["sleep", "infinity"]}
      - {name: alpine-b, image: "alpine:3.20", command: ["sleep", "infinity"]}
      - {name: alpine-c, image: "alpine:3.22", command: ["sleep", "infinity"]}
EOF
rm -f /home/candidate/alpine.spdx
exit 0

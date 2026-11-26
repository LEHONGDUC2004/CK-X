#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
kubectl create namespace relative --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata: {name: nodeport-deployment, namespace: relative}
spec:
  replicas: 2
  selector: {matchLabels: {app: nodeport-deployment}}
  template:
    metadata: {labels: {app: nodeport-deployment}}
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
EOF
exit 0

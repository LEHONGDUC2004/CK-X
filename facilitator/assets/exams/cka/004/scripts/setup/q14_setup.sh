#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
node-exec cluster2-control-plane <<'EOF'
sed -i 's|    - --kubeconfig=/etc/kubernetes/scheduler.conf|    - --kubeconfig=/etc/kubernetes/kube-scheduler.conf|' /etc/kubernetes/manifests/kube-scheduler.yaml
EOF
sleep 20
kubectl create namespace scheduling --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata: {name: web, namespace: scheduling}
spec:
  replicas: 2
  selector: {matchLabels: {app: web}}
  template:
    metadata: {labels: {app: web}}
    spec:
      tolerations:
      - {key: node-role.kubernetes.io/control-plane, operator: Exists, effect: NoSchedule}
      containers:
      - {name: nginx, image: nginx:1.27-alpine}
EOF
exit 0

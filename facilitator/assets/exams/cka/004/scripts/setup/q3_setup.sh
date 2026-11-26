#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
kubectl label node cluster1-worker2 workload=wordpress --overwrite
kubectl taint node cluster1-worker2 dedicated=wordpress:NoSchedule --overwrite
kubectl create namespace relative-fawn --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: wordpress
  namespace: relative-fawn
  labels: {app: wordpress}
spec:
  replicas: 3
  selector:
    matchLabels: {app: wordpress}
  template:
    metadata:
      labels: {app: wordpress}
    spec:
      nodeSelector: {workload: wordpress}
      tolerations:
      - {key: dedicated, operator: Equal, value: wordpress, effect: NoSchedule}
      initContainers:
      - name: init-db
        image: busybox:1.37
        command: ["sh", "-c", "echo preparing database schema; sleep 2"]
        resources:
          requests: {cpu: "40", memory: 200Gi}
      containers:
      - name: wordpress
        image: httpd:2.4-alpine
        resources:
          requests: {cpu: "40", memory: 200Gi}
EOF
exit 0

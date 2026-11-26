#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata: {name: synergy-leverager, namespace: default}
spec:
  replicas: 1
  selector: {matchLabels: {app: synergy-leverager}}
  template:
    metadata: {labels: {app: synergy-leverager}}
    spec:
      containers:
      - name: synergy-leverager
        image: busybox:1.37
        command: ["/bin/sh", "-c", "i=0; while true; do i=$((i+1)); echo \"$(date) INFO synergy event $i\" >> /var/log/synergy-leverager.log; sleep 2; done"]
EOF
exit 0

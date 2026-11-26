#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
node-exec cluster2-control-plane <<'EOF'
mkdir -p /etc/kubernetes/logpolicy /var/log/kubernetes
cat > /etc/kubernetes/logpolicy/audit-policy.yaml <<'YAML'
apiVersion: audit.k8s.io/v1
kind: Policy
# Do not generate events for the RequestReceived stage
omitStages:
- "RequestReceived"
rules:
# Do not log read-only requests of the kubelet and system components to node leases
- level: None
  resources:
  - group: "coordination.k8s.io"
    resources: ["leases"]
# TODO: add your rules below
YAML
EOF
exit 0

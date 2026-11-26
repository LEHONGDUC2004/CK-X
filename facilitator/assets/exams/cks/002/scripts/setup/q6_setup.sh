#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Namespace
metadata: {name: rbac-dev}
---
apiVersion: v1
kind: ServiceAccount
metadata: {name: dev-sa, namespace: rbac-dev}
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata: {name: dev-role, namespace: rbac-dev}
rules:
- apiGroups: ["*"]
  resources: ["*"]
  verbs: ["*"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata: {name: dev-rb, namespace: rbac-dev}
roleRef: {apiGroup: rbac.authorization.k8s.io, kind: Role, name: dev-role}
subjects:
- {kind: ServiceAccount, name: dev-sa, namespace: rbac-dev}
EOF
exit 0

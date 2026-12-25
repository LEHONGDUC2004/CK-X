#!/bin/bash
# Q6: ServiceAccount bound to an over-broad Role
kubectl delete namespace rbac-dev --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace rbac-dev >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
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
YAML
exit 0

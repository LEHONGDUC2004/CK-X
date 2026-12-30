#!/usr/bin/env bash
set -euo pipefail
[[ $(kubectl config current-context) == cka-drills ]] || { echo 'Cần context cka-drills'; exit 1; }
k(){ kubectl -n cka-drills "$@"; }
k apply -f - <<'ENDLAB'
apiVersion: v1
kind: ServiceAccount
metadata:
  name: robot
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: reader
rules:
- apiGroups:
  - ''
  resources:
  - pods
  verbs:
  - get
ENDLAB

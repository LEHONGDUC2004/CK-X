#!/usr/bin/env bash
set -euo pipefail
[[ $(kubectl config current-context) == cka-drills ]] || { echo 'Cần context cka-drills'; exit 1; }
k(){ kubectl -n cka-drills "$@"; }
k apply -f - <<'ENDLAB'
apiVersion: v1
kind: ConfigMap
metadata:
  name: settings
data:
  MODE: debug
  REGION: asia
ENDLAB

#!/usr/bin/env bash
set -euo pipefail
[[ $(kubectl config current-context) == cka-drills ]] || { echo 'Cần context cka-drills'; exit 1; }
k(){ kubectl -n cka-drills "$@"; }
k apply -f - <<'ENDLAB'
apiVersion: v1
kind: Service
metadata:
  name: portal
spec:
  selector:
    app: gone
  ports:
  - port: 80
    targetPort: 80
ENDLAB

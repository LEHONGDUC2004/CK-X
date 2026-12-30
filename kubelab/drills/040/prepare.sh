#!/usr/bin/env bash
set -euo pipefail
[[ $(kubectl config current-context) == cka-drills ]] || { echo 'Cần context cka-drills'; exit 1; }
k(){ kubectl -n cka-drills "$@"; }
k apply -f - <<'ENDLAB'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: edge
spec:
  rules:
  - host: store.test
    http:
      paths:
      - path: /shop
        pathType: Prefix
        backend:
          service:
            name: portal
            port:
              number: 8088
ENDLAB

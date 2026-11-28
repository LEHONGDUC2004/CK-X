#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for _ in $(seq 1 10); do v=$(kubectl get pvc fast-pvc -n fast -o jsonpath='{.status.phase} {.spec.volumeName}' 2>/dev/null); [[ $v == "Bound fast-pv" ]] && exit 0; sleep 3; done
fail "PVC fast-pvc is '$v' (expected Bound to fast-pv)"

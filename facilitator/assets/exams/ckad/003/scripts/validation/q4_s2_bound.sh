#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get pvc archive-pvc -n archive -o jsonpath='{.status.phase}|{.spec.volumeName}' 2>/dev/null) || fail "PVC archive-pvc not found in namespace archive"
[[ $s == 'Bound|archive-pv' ]] || fail "PVC archive-pvc phase|volume = $s (expected: Bound|archive-pv)"

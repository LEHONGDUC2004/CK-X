#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for i in 0 1 2; do
    [[ $(kubectl get pvc data-kv-$i -n kvstore -o jsonpath='{.status.phase}' 2>/dev/null) == Bound ]] || fail "PVC data-kv-$i is not Bound"
done

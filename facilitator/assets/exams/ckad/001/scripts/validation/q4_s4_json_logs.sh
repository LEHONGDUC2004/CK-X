#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get pod legacy -n adapter >/dev/null 2>&1 || fail "Pod legacy not found in namespace adapter"
for _ in $(seq 1 10); do
    kubectl logs legacy -n adapter -c formatter --tail=3 2>/dev/null | grep -Eq '^\{"ts":[0-9]+,"level":"info","msg":"tick"\}$' && exit 0
    sleep 3
done
fail "Logs of container formatter do not show the log lines as JSON"

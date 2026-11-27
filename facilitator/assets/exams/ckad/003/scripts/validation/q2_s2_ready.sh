#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get sts kv -n kvstore >/dev/null 2>&1 || fail "StatefulSet kv not found in namespace kvstore"
for _ in $(seq 1 30); do
    [[ $(kubectl get sts kv -n kvstore -o jsonpath='{.status.readyReplicas}') == 3 ]] && exit 0
    sleep 3
done
fail "StatefulSet kv does not have 3 ready Pods"

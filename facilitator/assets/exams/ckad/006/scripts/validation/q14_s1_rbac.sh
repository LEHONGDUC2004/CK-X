#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get sa ci-bot -n ci >/dev/null 2>&1 || fail "ServiceAccount ci-bot not found in namespace ci"
as=system:serviceaccount:ci:ci-bot
for v in get list update; do [[ $(kubectl auth can-i $v deployments -n ci --as=$as 2>/dev/null) == yes ]] || fail "ci-bot cannot $v deployments in ci"; done
for x in "delete deployments ci" "create deployments ci" "patch deployments ci" "list secrets ci" "list deployments default" "watch deployments ci" "deletecollection deployments ci" "get pods ci" "get secrets ci" "update secrets ci"; do
    set -- $x; [[ $(kubectl auth can-i $1 $2 -n $3 --as=$as 2>/dev/null) == no ]] || fail "ci-bot may also $1 $2 in $3"
done

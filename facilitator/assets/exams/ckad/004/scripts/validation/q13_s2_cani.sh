#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get serviceaccount deployer -n apps >/dev/null 2>&1 || fail "ServiceAccount deployer not found in namespace apps"
as=system:serviceaccount:apps:deployer
can() { kubectl auth can-i "$1" "$2" -n "$3" --as=$as 2>/dev/null; }
for v in get list patch; do [[ $(can $v deployments apps) == yes ]] || fail "deployer cannot $v deployments in apps"; done
[[ $(can watch pods apps) == yes ]] || fail "deployer cannot watch pods in apps"
for x in "delete deployments apps" "update deployments apps" "create deployments apps" "get secrets apps" "list pods apps" "list deployments default" "watch deployments apps" "get pods apps" "patch pods apps" "delete pods apps"; do
    set -- $x; [[ $(can $1 $2 $3) == no ]] || fail "deployer may also $1 $2 in $3 (only get/list/patch deployments and watch pods in apps are allowed)"
done

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
as=system:serviceaccount:logs7:debugger
b=$(kubectl get rolebinding debug -n logs7 -o json 2>/dev/null) || fail "RoleBinding debug not found"
kubectl get role debug -n logs7 >/dev/null 2>&1 || fail "Role debug not found"
jq -e '.roleRef.kind=="Role" and .roleRef.name=="debug"' <<<"$b" >/dev/null || fail "RoleBinding debug does not bind Role debug"
[[ $(kubectl auth can-i get secrets -n logs7 --as=$as 2>/dev/null) == no ]] || fail "debugger may also read secrets"
# Subresources need --subresource: "pods/log" would mean the Pod named "log".
for x in "get pods" "list pods" "get pods --subresource=log"; do [[ $(kubectl auth can-i $x -n logs7 --as=$as 2>/dev/null) == yes ]] || fail "debugger cannot $x"; done

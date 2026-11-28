#!/bin/bash
. "$(dirname "$0")/_lib.sh"
b=$(kubectl get rolebinding deployer -n apps -o json 2>/dev/null) || fail "RoleBinding deployer not found in namespace apps"
jq -e '.roleRef.kind=="Role" and .roleRef.name=="deployer"' <<<"$b" >/dev/null || fail "RoleBinding deployer refers to $(jq -r '"\(.roleRef.kind)/\(.roleRef.name)"' <<<"$b") (expected Role/deployer)"
jq -e 'any(.subjects[]?; .kind=="ServiceAccount" and .name=="deployer" and (.namespace // "apps")=="apps")' <<<"$b" >/dev/null || fail "RoleBinding deployer has no subject ServiceAccount apps/deployer"

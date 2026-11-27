#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(kubectl get deploy catalog -n shopfront -o jsonpath='{.metadata.annotations.deployment\.kubernetes\.io/revision}' 2>/dev/null) || fail "Deployment catalog not found in namespace shopfront"
[[ $r == 2 ]] || fail "Deployment catalog is at revision $r (both changes must land in exactly one new revision: 2)"

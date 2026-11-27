#!/bin/bash
. "$(dirname "$0")/_lib.sh"
rev=$(kubectl get deploy cart -n cart -o jsonpath='{.metadata.annotations.deployment\.kubernetes\.io/revision}' 2>/dev/null) || fail "Deployment cart not found in namespace cart"
c=$(kubectl get rs -n cart -o json | jq -r --arg r "$rev" '.items[] | select(.metadata.annotations["deployment.kubernetes.io/revision"]==$r) | .metadata.annotations["kubernetes.io/change-cause"] // empty')
[[ $c == 'upgrade to 1.26' ]] || fail "The current revision $rev has change-cause '${c}' (expected: upgrade to 1.26)"

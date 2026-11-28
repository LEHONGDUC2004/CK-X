#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get serviceaccount default -n private -o json 2>/dev/null | jq -e 'any(.imagePullSecrets[]?; .name=="regcred")' >/dev/null || fail "ServiceAccount default in private has no imagePullSecret regcred"
p=$(kubectl run ckx-pull-test -n private --image=nginx:1.25-alpine --dry-run=server -o json 2>/dev/null) || fail "could not dry-run a Pod in namespace private"
jq -e 'any(.spec.imagePullSecrets[]?; .name=="regcred")' <<<"$p" >/dev/null || fail "a new Pod in namespace private does not get imagePullSecret regcred"

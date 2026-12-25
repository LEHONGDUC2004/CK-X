#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl -n reports get secret reporter-token >/dev/null 2>&1 && fail "Secret reporter-token still exists"
n=$(kubectl -n reports get secret -o json | jq '[.items[] | select(.type=="kubernetes.io/service-account-token")] | length')
[[ $n == 0 ]] || fail "$n long-lived token Secret(s) left in reports"
kubectl -n reports get sa reporter >/dev/null 2>&1 || fail "ServiceAccount reporter was deleted"
exit 0

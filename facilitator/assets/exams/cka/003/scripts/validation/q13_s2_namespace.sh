#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get ns edge13 >/dev/null 2>&1 || fail "namespace edge13 not found"
# the dry-run Pod needs the default ServiceAccount, which may lag after an API server restart
for _ in $(seq 1 30); do kubectl -n edge13 get serviceaccount default >/dev/null 2>&1 && break; sleep 2; done
s=$(kubectl run ckx-probe -n edge13 --image=nginx:1.25-alpine --dry-run=server -o json 2>/dev/null | jq -c '.spec.nodeSelector')
[[ $s == '{"role":"edge"}' ]] || fail "a new Pod in edge13 gets nodeSelector $s (expected {\"role\":\"edge\"})"

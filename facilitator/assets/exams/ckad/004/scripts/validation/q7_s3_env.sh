#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy catalog -n catalog-prod -o json 2>/dev/null) || fail "Deployment catalog not found in namespace catalog-prod"
jq -e 'any(.spec.template.spec.containers[] | select(.name=="catalog") | .env[]?; .name=="DB_USER" and (.valueFrom.secretKeyRef.name // "" | test("^db-creds-")) and .valueFrom.secretKeyRef.key=="DB_USER")' <<<"$d" >/dev/null \
    || fail "env DB_USER of container catalog is not taken from key DB_USER of the generated Secret db-creds-<hash>"
rollout_ok catalog catalog-prod || fail "Deployment catalog is not fully rolled out"
p=$(live_pods catalog catalog-prod | head -1)
v=$(kubectl exec "$p" -n catalog-prod -c catalog -- printenv DB_USER 2>/dev/null)
[[ $v == catalog ]] || fail "DB_USER in Pod $p is '$v' (expected catalog)"

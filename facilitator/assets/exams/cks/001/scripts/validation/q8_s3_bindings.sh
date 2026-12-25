#!/bin/bash
. "$(dirname "$0")/_lib.sh"
b=$(kubectl get clusterrolebinding -o json | jq '[.items[] | select(.roleRef.name=="cluster-admin") | select((.subjects // [])[] | select(.kind=="ServiceAccount" and .name=="ci-bot"))] | length')
[[ $b == 0 ]] || fail "a ClusterRoleBinding still gives ci-bot cluster-admin"
r=$(kubectl -n cicd get rolebinding -o json | jq '[.items[] | select((.subjects // [])[] | select(.kind=="ServiceAccount" and .name=="ci-bot"))] | length')
[[ $r -ge 1 ]] || fail "no RoleBinding for ci-bot in cicd"
exit 0

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(helm ls -a -n helm-apps -o json 2>/dev/null | jq -r '.[] | select(.name=="blog") | "\(.chart)|\(.status)"')
[[ $s == blog-*'|deployed' ]] || fail "Release blog chart|status = ${s:-missing} (expected: blog-<version>|deployed)"
r=$(helm get values blog -n helm-apps --all -o json 2>/dev/null | jq -r '.replicaCount')
[[ $r == 2 ]] || fail "Release blog has replicaCount=$r (expected: 2)"
rollout_ok blog helm-apps || fail "Deployment blog is not ready"
[[ $(kubectl get deploy blog -n helm-apps -o jsonpath='{.status.readyReplicas}') == 2 ]] || fail "Deployment blog does not run 2 ready replicas"

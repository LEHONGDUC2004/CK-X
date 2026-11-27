#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy -n edge -l app.kubernetes.io/instance=edge -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
[[ -n $d ]] || fail "No Deployment of release edge in namespace edge"
rollout_ok "$d" edge || fail "Deployment $d of release edge is not ready"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy billing -n billing -o json 2>/dev/null) || fail "Deployment billing not found in namespace billing"
c=$(jq -c '.spec.template.spec.containers[0] | {image, command}' <<<"$d")
[[ $c == '{"image":"nginx:1.26-alpine","command":null}' ]] || fail "billing runs $c (expected the last working revision)"
rollout_ok billing billing || fail "Deployment billing is not fully rolled out"

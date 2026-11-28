#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy portal -n release -o json 2>/dev/null) || fail "Deployment portal not found in namespace release"
c=$(jq -c '.spec.template.spec.containers[0] | {image, env}' <<<"$d")
[[ $c == '{"image":"nginx:1.26-alpine","env":null}' ]] || fail "portal runs $c (expected the template of v1.1 new ui)"
rollout_ok portal release || fail "Deployment portal is not fully rolled out"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
img=$(kubectl get deploy cart -n cart -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null) || fail "Deployment cart not found in namespace cart"
[[ $img == nginx:1.26-alpine ]] || fail "Deployment cart uses image $img (expected: nginx:1.26-alpine)"
rollout_ok cart cart || fail "Deployment cart rollout is not complete"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
img=$(kubectl get deploy webapp -n web -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null) || fail "Deployment webapp not found in namespace web"
[[ $img == nginx:1.26-alpine ]] || fail "Deployment webapp runs $img (expected: nginx:1.26-alpine)"
rollout_ok webapp web || fail "Deployment webapp is not ready"

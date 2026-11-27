#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get deploy web-v2 -n canary -o jsonpath='{.spec.replicas}|{.spec.template.spec.containers[0].image}' 2>/dev/null) || fail "Deployment web-v2 not found in namespace canary"
[[ $s == '1|nginx:1.26-alpine' ]] || fail "web-v2 replicas|image = $s (expected: 1|nginx:1.26-alpine)"
rollout_ok web-v2 canary || fail "Deployment web-v2 is not ready"

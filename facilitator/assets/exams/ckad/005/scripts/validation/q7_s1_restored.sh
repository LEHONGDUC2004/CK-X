#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy catalog -n rollout -o json 2>/dev/null) || fail "Deployment catalog not found in namespace rollout"
jq -e '.spec.template.spec.containers[0].image=="nginx:1.25-alpine"' <<<"$d" >/dev/null || fail "catalog runs $(jq -r '.spec.template.spec.containers[0].image' <<<"$d") (expected the working nginx:1.25-alpine)"
rollout_ok catalog rollout || fail "Deployment catalog is not fully rolled out"

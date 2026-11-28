#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy worker -n stage -o json 2>/dev/null) || fail "Deployment worker not found in namespace stage"
jq -e '[.spec.template.spec.containers[].image]==["nginx:1.25-alpine"]' <<<"$d" >/dev/null || fail "Deployment worker uses $(jq -c '[.spec.template.spec.containers[].image]' <<<"$d") (expected nginx:1.25-alpine)"
rollout_ok worker stage || fail "Deployment worker is not fully rolled out"

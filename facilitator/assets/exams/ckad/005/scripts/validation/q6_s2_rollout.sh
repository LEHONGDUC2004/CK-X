#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy payments-api -n team-b -o json 2>/dev/null) || fail "Deployment payments-api not found in namespace team-b"
jq -e '.spec.template.spec.containers[0].image=="nginx:1.26-alpine"' <<<"$d" >/dev/null || fail "payments-api runs $(jq -r '.spec.template.spec.containers[0].image' <<<"$d") (expected nginx:1.26-alpine)"
rollout_ok payments-api team-b || fail "Deployment payments-api is not fully rolled out"

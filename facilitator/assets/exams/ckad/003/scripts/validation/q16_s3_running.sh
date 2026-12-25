#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy pricer -n pricing -o json 2>/dev/null) || fail "Deployment pricer not found in namespace pricing"
jq -e 'any(.spec.template.spec.containers[]; any(.envFrom[]?; .configMapRef.name=="rates-v2") or any(.env[]?; .name=="RATE" and .valueFrom.configMapKeyRef.name=="rates-v2"))' <<<"$d" >/dev/null || fail "Deployment pricer does not load RATE from ConfigMap rates-v2"
rollout_ok pricer pricing || fail "Deployment pricer rollout is not complete"
[[ $(kubectl exec "$(live_pods pricer pricing | head -1)" -n pricing -- printenv RATE 2>/dev/null) == 1.2 ]] || fail "The running pricer Pod does not see RATE=1.2"

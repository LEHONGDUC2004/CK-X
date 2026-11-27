#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy pricer -n pricing >/dev/null 2>&1 || fail "Deployment pricer not found in namespace pricing"
rollout_ok pricer pricing || fail "Deployment pricer rollout is not complete"
[[ $(kubectl exec "$(live_pods pricer pricing | head -1)" -n pricing -- printenv RATE 2>/dev/null) == 1.2 ]] || fail "The running pricer Pod does not see RATE=1.2"

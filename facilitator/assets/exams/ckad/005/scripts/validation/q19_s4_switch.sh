#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy checkout-green -n checkout >/dev/null 2>&1 || fail "Deployment checkout-green not found"
[[ $(kubectl get deploy checkout-green -n checkout -o jsonpath='{.spec.replicas}') == 3 ]] || fail "checkout-green does not run 3 replicas"
rollout_ok checkout-green checkout || fail "checkout-green does not run 3 ready Pods"
[[ $(kubectl get deploy checkout-blue -n checkout -o jsonpath='{.spec.replicas}' 2>/dev/null) == 0 ]] || fail "checkout-blue is not scaled to 0"
# Old blue Pods may still be terminating right after the switch: let endpoints settle, then allow retries.
for _ in $(seq 1 15); do [[ -z $(kubectl get pods -n checkout -l version=blue -o name 2>/dev/null) ]] && break; sleep 2; done
for _ in 1 2 3; do
    r=$(probe sh -c 'for i in $(seq 1 20); do curl -s -m 3 http://checkout.checkout/; done') || fail "check pod could not run"
    [[ $(grep -c '^green$' <<<"$r") == 20 ]] && break; sleep 3
done
[[ $(grep -c '^green$' <<<"$r") == 20 ]] || fail "not every request to Service checkout answers green: $(sort <<<"$r" | uniq -c | tr '\n' ' ')"

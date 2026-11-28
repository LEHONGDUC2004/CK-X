#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get deploy docs -n docs >/dev/null 2>&1 || fail "Deployment docs not found in namespace docs"
rollout_ok docs docs || fail "Deployment docs is not fully rolled out"
pods=$(live_pods docs docs); [[ $(wc -w <<<"$pods") -eq 2 ]] || fail "expected 2 Pods, found: $pods"
for p in $pods; do
    ip=$(kubectl get pod "$p" -n docs -o jsonpath='{.status.podIP}')
    r=$(probe curl -s -m 5 "http://$ip/") || fail "check pod could not run"
    [[ $r == "served by $p" ]] || fail "Pod $p answers '$r' (expected 'served by $p')"
done

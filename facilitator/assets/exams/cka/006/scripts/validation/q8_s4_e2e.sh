#!/bin/bash
. "$(dirname "$0")/_lib.sh"
[[ $(kubectl get quota pods -n roll8 -o jsonpath='{.spec.hard.pods}' 2>/dev/null) == 3 ]] || fail "ResourceQuota pods was changed"
rollout_ok web roll8 || fail "the rollout of web is not complete"
for p in $(live_pods web roll8); do [[ $(kubectl get pod $p -n roll8 -o jsonpath='{.spec.containers[0].image}') == nginx:1.27-alpine ]] || fail "Pod $p does not run nginx:1.27-alpine"; done
[[ $(live_pods web roll8 | wc -l) == 3 ]] || fail "web does not run 3 Pods"

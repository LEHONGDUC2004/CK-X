#!/bin/bash
. "$(dirname "$0")/_lib.sh"
rollout_ok web roll8 || fail "the rollout of web is not complete"
for p in $(live_pods web roll8); do [[ $(kubectl get pod $p -n roll8 -o jsonpath='{.spec.containers[0].image}') == nginx:1.27-alpine ]] || fail "Pod $p does not run nginx:1.27-alpine"; done
[[ $(live_pods web roll8 | wc -l) == 3 ]] || fail "web does not run 3 Pods"

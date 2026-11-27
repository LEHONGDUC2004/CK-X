#!/bin/bash
. "$(dirname "$0")/_lib.sh"
p=$(kubectl get deploy catalog -n shopfront -o jsonpath='{.spec.paused}' 2>/dev/null) || fail "Deployment catalog not found in namespace shopfront"
[[ $p != true ]] || fail "Deployment catalog is still paused"
[[ $(kubectl get deploy catalog -n shopfront -o jsonpath='{.spec.template.spec.containers[0].image}') == nginx:1.26-alpine ]] || fail "Deployment catalog does not run the new image"
rollout_ok catalog shopfront || fail "Deployment catalog rollout is not complete"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy queue -n queue -o json 2>/dev/null) || fail "Deployment queue not found in namespace queue"
jq -e 'any(.spec.template.spec.containers[]; .name=="queue" and .image=="nginx:1.26-alpine")' <<<"$d" >/dev/null || fail "container queue does not use nginx:1.26-alpine"
rollout_ok queue queue || fail "Deployment queue is not fully rolled out"
for p in $(live_pods queue queue); do
    i=$(kubectl get pod "$p" -n queue -o jsonpath='{.spec.containers[?(@.name=="queue")].image}')
    [[ $i == nginx:1.26-alpine ]] || fail "Pod $p still runs $i"
done

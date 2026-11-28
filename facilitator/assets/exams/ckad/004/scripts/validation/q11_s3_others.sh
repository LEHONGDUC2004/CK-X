#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for d in front back; do
    g=$(kubectl get deploy $d -n stage -o jsonpath='{.metadata.generation} {.spec.template.spec.containers[0].image}' 2>/dev/null) || fail "Deployment $d not found"
    [[ $g == "1 nginx:1.25-alpine" ]] || fail "Deployment $d was changed ($g)"
done
for d in front back worker; do rollout_ok $d stage || fail "Deployment $d is not ready"; done

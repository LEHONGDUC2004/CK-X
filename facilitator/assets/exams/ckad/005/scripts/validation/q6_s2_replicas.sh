#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy -n colors -o json 2>/dev/null | jq -r '.items[] | select(.metadata.annotations["meta.helm.sh/release-name"]=="color") | .metadata.name' | head -1)
[[ -n $d ]] || fail "no Deployment of release color in namespace colors"
r=$(kubectl get deploy "$d" -n colors -o jsonpath='{.spec.replicas}')
[[ $r == 3 ]] || fail "Deployment $d has $r replicas (expected 3)"
. "$(dirname "$0")/q6_lib.sh"
[[ $(rerender 3 7 Deployment .spec.replicas) == 7 ]] || fail "the replica count does not come from the chart's values.yaml"
rollout_ok "$d" colors || fail "Deployment $d is not fully rolled out"

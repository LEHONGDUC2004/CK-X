#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy cache -n ml -o json 2>/dev/null) || fail "Deployment cache not found in namespace ml"
jq -e 'any(.spec.template.spec.affinity.nodeAffinity.requiredDuringSchedulingIgnoredDuringExecution.nodeSelectorTerms[]?.matchExpressions[]?; .key=="disktype" and .operator=="In" and .values==["ssd"])' <<<"$d" >/dev/null \
    || fail "cache has no required node affinity for disktype In [ssd]"

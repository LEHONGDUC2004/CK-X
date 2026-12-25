#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy web-ha -n ha1 -o json 2>/dev/null) || fail "Deployment web-ha not found in namespace ha1"
jq -e '.spec.template.metadata.labels as $l | any(.spec.template.spec.affinity.podAntiAffinity.requiredDuringSchedulingIgnoredDuringExecution[]?; .topologyKey=="kubernetes.io/hostname" and (.labelSelector as $s | ([($s.matchLabels // {}) | to_entries[] | $l[.key]==.value] + [$s.matchExpressions[]? | .operator=="In" and (.key as $k | .values | index($l[$k])) != null]) | length>0 and all))' <<<"$d" >/dev/null \
    || fail "web-ha has no required pod anti-affinity by hostname for its own Pods"
jq -e 'any(.spec.template.spec.affinity.nodeAffinity.preferredDuringSchedulingIgnoredDuringExecution[]?; any(.preference.matchExpressions[]?; .key=="zone" and .operator=="In" and .values==["a"]))' <<<"$d" >/dev/null || fail "web-ha has no preferred node affinity for zone=a"

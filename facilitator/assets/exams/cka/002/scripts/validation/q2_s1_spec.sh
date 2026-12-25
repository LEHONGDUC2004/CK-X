#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy frontend -n spread -o json 2>/dev/null) || fail "Deployment frontend not found in namespace spread"
jq -e '.spec.template.metadata.labels as $l | any(.spec.template.spec.topologySpreadConstraints[]?;
  .maxSkew==1 and .topologyKey=="kubernetes.io/hostname" and .whenUnsatisfiable=="DoNotSchedule" and ((.labelSelector.matchLabels // {} | to_entries) as $m | (.labelSelector.matchExpressions // []) as $e
  | ($m+$e|length)>0 and all($m[]; .value==$l[.key]) and all($e[]; .key as $k | ($l|has($k)) and (.operator=="Exists" or (.operator=="In" and any(.values[]; .==$l[$k]))))))' <<<"$d" >/dev/null \
    || fail "frontend has no topology spread constraint by hostname with maxSkew 1, DoNotSchedule and a selector for its Pods"

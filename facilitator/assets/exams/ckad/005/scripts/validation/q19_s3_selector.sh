#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get svc checkout -n checkout -o json 2>/dev/null | jq -c '.spec.selector // {}') || fail "Service checkout not found"
[[ $s != '{}' ]] || fail "Service checkout has no selector"
g=$(kubectl get deploy checkout-green -n checkout -o json | jq -c '.spec.template.metadata.labels')
b=$(kubectl get deploy checkout-blue -n checkout -o json | jq -c '.spec.template.metadata.labels')
jq -en --argjson s "$s" --argjson g "$g" --argjson b "$b" '($s|to_entries|all(.value==$g[.key])) and ($s|to_entries|all(.value==$b[.key])|not)' >/dev/null \
    || fail "Service checkout selector $s does not select only the green Pods"

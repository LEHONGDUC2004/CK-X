#!/bin/bash
. "$(dirname "$0")/_lib.sh"
j=$(kubectl get pod steady -n team -o json 2>/dev/null) || fail "Pod steady not found in namespace team"
img=$(jq -r '.spec.containers[0].image' <<<"$j")
[[ $img == nginx:1.25-alpine ]] || fail "Pod steady image = $img (expected: nginx:1.25-alpine)"
q=$(jq -r '.status.qosClass' <<<"$j")
[[ $q == Guaranteed ]] || fail "Pod steady QoS class = $q (expected: Guaranteed)"
pod_ready steady team || fail "Pod steady is not running"

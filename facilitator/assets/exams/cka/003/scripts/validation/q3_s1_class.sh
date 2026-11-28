#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get ingressclass -o json | jq -r '[.items[] | select(.metadata.annotations["ingressclass.kubernetes.io/is-default-class"]=="true") | .metadata.name] | join(" ")')
[[ $d == nginx ]] || fail "default IngressClasses: '$d' (expected only nginx)"

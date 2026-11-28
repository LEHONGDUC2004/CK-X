#!/bin/bash
. "$(dirname "$0")/_lib.sh"
. "$(dirname "$0")/q17_lib.sh"
b=$(built); [[ -n $b ]] || fail "kubectl kustomize /opt/course/17/overlays/prod fails"
i=$(jq -r '.[] | select(.kind=="Deployment" and .metadata.name=="ledger") | .spec.template.spec.containers[0].image' <<<"$b")
[[ $i == nginx:1.26-alpine ]] || fail "the overlay renders image $i (expected nginx:1.26-alpine)"

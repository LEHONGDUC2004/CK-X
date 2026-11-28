#!/bin/bash
. "$(dirname "$0")/_lib.sh"
. "$(dirname "$0")/q17_lib.sh"
b=$(built); [[ -n $b ]] || fail "kubectl kustomize /opt/course/17/overlays/prod fails"
jq -e 'any(.[]; .kind=="Deployment" and .metadata.name=="ledger" and .spec.replicas==3)' <<<"$b" >/dev/null || fail "the overlay renders ledger with $(jq -r '.[] | select(.kind=="Deployment") | .spec.replicas' <<<"$b") replicas (expected 3)"

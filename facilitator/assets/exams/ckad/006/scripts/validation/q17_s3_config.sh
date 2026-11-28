#!/bin/bash
. "$(dirname "$0")/_lib.sh"
. "$(dirname "$0")/q17_lib.sh"
b=$(built); [[ -n $b ]] || fail "kubectl kustomize /opt/course/17/overlays/prod fails"
v=$(jq -r '.[] | select(.kind=="ConfigMap" and (.metadata.name|startswith("ledger-config"))) | .data["app.properties"] // empty' <<<"$b")
[[ $v == "$(cat /opt/course/17/overlays/prod/app.properties)" ]] || fail "the generated ConfigMap has no key app.properties with the file content (keys: $(jq -c '[.[] | select(.kind=="ConfigMap") | .data | keys[]]' <<<"$b"))"

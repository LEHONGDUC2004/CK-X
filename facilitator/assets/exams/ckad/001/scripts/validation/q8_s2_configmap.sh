#!/bin/bash
. "$(dirname "$0")/_lib.sh"
v=$(kubectl get cm -n notes-stg -o json | jq -r '[.items[] | select(.metadata.name|startswith("stg-notes-env")) | .data.LOG_LEVEL][0] // empty')
[[ $v == debug ]] || fail "No ConfigMap stg-notes-env* in namespace notes-stg with LOG_LEVEL=debug"

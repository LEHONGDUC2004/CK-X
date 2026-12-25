#!/bin/bash
. "$(dirname "$0")/_lib.sh"
l=$(kubectl get ns legacy-apps -o json 2>/dev/null | ckx_jq -r '.metadata.labels | "\(.["pod-security.kubernetes.io/enforce"]) \(.["pod-security.kubernetes.io/warn"])"')
[[ $l == "baseline restricted" ]] || fail "labels enforce/warn = $l"
exit 0

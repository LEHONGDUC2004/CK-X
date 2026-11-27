#!/bin/bash
. "$(dirname "$0")/_lib.sh"
spec=$(kubectl get deploy logger -n logging -o json 2>/dev/null) || fail "Deployment logger not found in namespace logging"
# A regular container, or a native sidecar (initContainer with restartPolicy Always)
img=$(jq -r '.spec.template.spec | ([.containers[]?] + [.initContainers[]? | select(.restartPolicy=="Always")]) | .[] | select(.name=="log-shipper") | .image' <<<"$spec")
[[ -n $img ]] || fail "No sidecar container named log-shipper in Deployment logger"
[[ $img == busybox:1.36 ]] || fail "log-shipper uses image $img (expected: busybox:1.36)"

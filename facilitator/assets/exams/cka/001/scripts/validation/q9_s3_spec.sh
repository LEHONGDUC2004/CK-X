#!/bin/bash
. "$(dirname "$0")/_lib.sh"
p=$(kubectl get pod ping-static-cluster2-control-plane -n default -o json 2>/dev/null) || fail "mirror Pod ping-static-cluster2-control-plane not found"
jq -e '.metadata.labels.app=="ping" and .spec.containers[0].image=="busybox:1.36"' <<<"$p" >/dev/null || fail "ping-static has labels $(jq -c .metadata.labels <<<"$p") and image $(jq -r .spec.containers[0].image <<<"$p")"

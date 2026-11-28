#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get sts cache -n kv4 -o json 2>/dev/null) || fail "StatefulSet cache not found in namespace kv4"
jq -e '.spec.serviceName=="cache" and .spec.replicas==2' <<<"$s" >/dev/null || fail "StatefulSet cache does not use Service cache with 2 replicas"
for n in 0 1; do pod_ready cache-$n kv4 || fail "Pod cache-$n is not ready"; done

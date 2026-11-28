#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get sts kv -n kv -o json 2>/dev/null) || fail "StatefulSet kv not found in namespace kv"
[[ $(jq -r .spec.serviceName <<<"$s") == kv ]] || fail "StatefulSet kv uses serviceName '$(jq -r .spec.serviceName <<<"$s")' (the DNS names need Service kv)"
v=$(kubectl get svc kv -n kv -o json 2>/dev/null) || fail "Service kv not found"
jq -e '.spec.clusterIP=="None" and .spec.selector.app=="kv"' <<<"$v" >/dev/null || fail "Service kv is no longer headless or no longer selects the kv Pods"

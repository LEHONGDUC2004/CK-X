#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get svc legacy-db -n legacy -o json 2>/dev/null) || fail "Service legacy-db not found in namespace legacy"
jq -e '(.spec.selector // {})=={}' <<<"$s" >/dev/null || fail "Service legacy-db has a selector $(jq -c .spec.selector <<<"$s") (it must have none)"
jq -e '(.spec.type // "ClusterIP")=="ClusterIP" and any(.spec.ports[]; .port==5432)' <<<"$s" >/dev/null || fail "Service legacy-db is not a ClusterIP Service on port 5432"
l=$(kubectl get pod legacy-db -n legacy -o jsonpath='{.metadata.labels}' 2>/dev/null) || fail "Pod legacy-db not found"
[[ -z $l || $l == '{}' ]] || fail "Pod legacy-db was changed (labels $l)"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy orders -n orders -o json 2>/dev/null) || fail "Deployment orders not found in namespace orders"
# direct key reference, envFrom, or DB_HOST="$(VAR)" of a variable filled by one of the two
jq -e 'def ref: .valueFrom.configMapKeyRef | .name=="orders-config" and .key=="DB_HOST";
  .spec.template.spec.containers[] | select(.name=="orders")
  | (.env // []) as $e
  | [(.envFrom // [])[] | select(.configMapRef.name=="orders-config") | (.prefix // "") + "DB_HOST"] as $f
  | ([$e[] | select(.name=="DB_HOST")] | last) as $h
  | if $h == null then any($f[]; . == "DB_HOST")
    else ($h | ref) or any(($f + [$e[] | select(ref) | .name])[]; "$(\(.))" == $h.value) end' <<<"$d" >/dev/null \
    || fail "DB_HOST does not come from key DB_HOST of ConfigMap orders-config"

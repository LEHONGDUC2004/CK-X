#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy orders -n orders -o json 2>/dev/null) || fail "Deployment orders not found in namespace orders"
jq -e '.spec.template.spec.containers[] | select(.name=="orders")
  | (any(.env[]?; .name=="DB_HOST" and .valueFrom.configMapKeyRef.name=="orders-config" and .valueFrom.configMapKeyRef.key=="DB_HOST"))
    or (any(.envFrom[]?; .configMapRef.name=="orders-config") and (any(.env[]?; .name=="DB_HOST")|not))' <<<"$d" >/dev/null \
    || fail "DB_HOST does not come from key DB_HOST of ConfigMap orders-config"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy orders -n orders -o json 2>/dev/null) || fail "Deployment orders not found in namespace orders"
jq -e '.spec.template.spec as $p | [$p.volumes[]? | select(.secret.secretName=="orders-cert" or any(.projected.sources[]?; .secret.name=="orders-cert")) | .name] as $v
  | any($p.containers[] | select(.name=="orders") | .volumeMounts[]?; (.mountPath|rtrimstr("/") | . == "/etc/tls" or startswith("/etc/tls/")) and (.name as $n | $v | index($n)))' <<<"$d" >/dev/null \
    || fail "/etc/tls is not mounted from Secret orders-cert"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get secret shop-tls -n secure16 -o json 2>/dev/null) || fail "Secret shop-tls not found in namespace secure16"
jq -e '.type=="kubernetes.io/tls"' <<<"$s" >/dev/null || fail "Secret shop-tls has type $(jq -r .type <<<"$s") (expected kubernetes.io/tls)"
[[ $(jq -r '.data["tls.crt"] // empty' <<<"$s" | base64 -d) == "$(cat /opt/course/16/tls.crt)" ]] || fail "tls.crt of Secret shop-tls is not /opt/course/16/tls.crt"
[[ $(jq -r '.data["tls.key"] // empty' <<<"$s" | base64 -d) == "$(cat /opt/course/16/tls.key)" ]] || fail "tls.key of Secret shop-tls is not /opt/course/16/tls.key"

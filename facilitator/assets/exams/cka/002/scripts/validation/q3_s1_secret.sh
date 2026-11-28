#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get secret shop-tls -n shop3 -o json 2>/dev/null) || fail "Secret shop-tls not found in namespace shop3"
jq -e '.type=="kubernetes.io/tls"' <<<"$s" >/dev/null || fail "shop-tls has type $(jq -r .type <<<"$s")"
[[ $(jq -r '.data["tls.crt"]' <<<"$s" | base64 -d) == "$(cat /opt/course/3/tls.crt)" && $(jq -r '.data["tls.key"]' <<<"$s" | base64 -d) == "$(cat /opt/course/3/tls.key)" ]] || fail "shop-tls does not hold /opt/course/3/tls.crt and tls.key"

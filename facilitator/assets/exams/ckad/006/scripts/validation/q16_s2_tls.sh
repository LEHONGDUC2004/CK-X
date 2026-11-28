#!/bin/bash
. "$(dirname "$0")/_lib.sh"
i=$(kubectl get ingress shop -n secure16 -o json 2>/dev/null) || fail "Ingress shop not found in namespace secure16"
jq -e 'any(.spec.tls[]?; .secretName=="shop-tls" and ((.hosts // [])|index("secure.shop.local")))' <<<"$i" >/dev/null || fail "Ingress shop does not use Secret shop-tls for host secure.shop.local: $(jq -c .spec.tls <<<"$i")"

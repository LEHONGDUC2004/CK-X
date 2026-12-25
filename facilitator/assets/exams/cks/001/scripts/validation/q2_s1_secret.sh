#!/bin/bash
. "$(dirname "$0")/_lib.sh"
t=$(kubectl -n shop get secret shop-tls -o jsonpath='{.type}' 2>/dev/null); [[ $t == kubernetes.io/tls ]] || fail "Secret shop-tls missing or not type kubernetes.io/tls ($t)"
c=$(kubectl -n shop get secret shop-tls -o jsonpath='{.data.tls\.crt}' | base64 -d); k=$(kubectl -n shop get secret shop-tls -o jsonpath='{.data.tls\.key}' | base64 -d)
[[ "$c" == "$(cat /opt/course/2/shop.crt)" ]] || fail "tls.crt differs from /opt/course/2/shop.crt"
[[ "$k" == "$(cat /opt/course/2/shop.key)" ]] || fail "tls.key differs from /opt/course/2/shop.key"
exit 0

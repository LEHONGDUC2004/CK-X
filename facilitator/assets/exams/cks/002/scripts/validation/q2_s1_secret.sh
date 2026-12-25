#!/bin/bash
. "$(dirname "$0")/_lib.sh"
t=$(kubectl -n secure-web get secret web-cert -o jsonpath='{.type}' 2>/dev/null)
[ "$t" = "kubernetes.io/tls" ] || fail "web-cert type=${t:-missing}"
c=$(kubectl -n secure-web get secret web-cert -o jsonpath='{.data.tls\.crt}' | base64 -d | sha256sum | cut -d' ' -f1)
k=$(kubectl -n secure-web get secret web-cert -o jsonpath='{.data.tls\.key}' | base64 -d | sha256sum | cut -d' ' -f1)
[ "$c" = "$(sha256sum /opt/course/2/web.k8s.local.crt | cut -d' ' -f1)" ] || fail "tls.crt differs from the provided certificate"
[ "$k" = "$(sha256sum /opt/course/2/web.k8s.local.key | cut -d' ' -f1)" ] || fail "tls.key differs from the provided key"
ok "TLS Secret holds the given certificate and key"

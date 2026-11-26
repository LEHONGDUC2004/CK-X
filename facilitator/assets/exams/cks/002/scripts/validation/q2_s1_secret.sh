#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
t=$(kubectl -n secure-web get secret web-cert -o jsonpath='{.type}' 2>/dev/null)
[ "$t" = "kubernetes.io/tls" ] || fail "web-cert type=$t"
a=$(kubectl -n secure-web get secret web-cert -o jsonpath='{.data.tls\.crt}' | base64 -d | sha256sum | cut -d' ' -f1)
b=$(sha256sum /home/candidate/web/web.k8s.local.crt | cut -d' ' -f1)
[ "$a" = "$b" ] && ok "certificate matches" || fail "tls.crt differs from the provided file"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get ingress shop -n shop >/dev/null 2>&1 || fail "Ingress shop not found in namespace shop"
for _ in $(seq 1 6); do
    r=$(probe curl -s -m 5 -H 'Host: shop.local' http://ingress-nginx-controller.ingress-nginx.svc.cluster.local/api/orders)
    [[ $r == api-ok ]] && exit 0
    sleep 3
done
fail "http://shop.local/api/orders through the Ingress returns '$r' (expected: api-ok)"

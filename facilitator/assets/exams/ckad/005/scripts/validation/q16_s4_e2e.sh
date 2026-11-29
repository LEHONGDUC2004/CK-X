#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get ingress storefront -n storefront >/dev/null 2>&1 || fail "Ingress storefront not found"
for _ in $(seq 1 6); do
    r=$(probe curl -s -m 5 -H 'Host: shop.local' http://ingress-nginx-controller.ingress-nginx.svc.cluster.local/api/items); rc=$?
    [[ $rc == 2 ]] && fail "check pod could not run"
    [[ $r == items-ok ]] && exit 0; sleep 3
done
fail "http://shop.local/api/items through the Ingress returns '$r' (expected items-ok)"

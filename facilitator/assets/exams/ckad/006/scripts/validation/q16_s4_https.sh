#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get ingress shop -n secure16 >/dev/null 2>&1 || fail "Ingress shop not found in namespace secure16"
ip=$(kubectl get svc ingress-nginx-controller -n ingress-nginx -o jsonpath='{.spec.clusterIP}')
for _ in $(seq 1 6); do
    r=$(probe curl -skv --stderr - --resolve "secure.shop.local:443:$ip" https://secure.shop.local/)
    [[ $r == *'subject: CN=secure.shop.local'* && $r == *secure-shop* ]] && exit 0
    sleep 3
done
fail "https://secure.shop.local does not answer secure-shop with the secure.shop.local certificate"

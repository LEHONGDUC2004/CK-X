#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get ingress secure -n secure >/dev/null 2>&1 || fail "Ingress secure not found in namespace secure"
ip=$(kubectl get svc ingress-nginx-controller -n ingress-nginx -o jsonpath='{.spec.clusterIP}')
for _ in $(seq 1 6); do
    r=$(probe curl -skv --stderr - --resolve "secure.local:443:$ip" https://secure.local/docs/index.html)
    [[ $r == *'subject: CN=secure.local'* && $r == *docs-ok* ]] && exit 0
    sleep 3
done
fail "https://secure.local/docs does not answer docs-ok with the secure.local certificate"

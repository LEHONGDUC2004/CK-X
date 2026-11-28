#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for ip in $(kubectl get nodes -o jsonpath='{.items[*].status.addresses[?(@.type=="InternalIP")].address}'); do
    ok=0; for _ in 1 2 3; do [[ $(probe curl -s -m 5 "http://$ip:30500/") == shop-ok ]] && { ok=1; break; }; sleep 3; done
    [[ $ok == 1 ]] || fail "http://$ip:30500 does not answer shop-ok"
done

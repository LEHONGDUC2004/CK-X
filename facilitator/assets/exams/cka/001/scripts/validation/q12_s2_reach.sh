#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get svc web-np -n nodeport >/dev/null 2>&1 || fail "Service web-np not found in namespace nodeport"
for ip in $(kubectl get nodes -o jsonpath='{.items[*].status.addresses[?(@.type=="InternalIP")].address}'); do
    ok=0; for _ in 1 2 3; do r=$(probe curl -s -m 5 "http://$ip:30111/") && [[ $r == *"Welcome to nginx"* ]] && { ok=1; break; }; sleep 3; done
    [[ $ok == 1 ]] || fail "http://$ip:30111 does not answer with the nginx page"
done

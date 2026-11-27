#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get svc store-np -n store >/dev/null 2>&1 || fail "Service store-np not found in namespace store"
ip=$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
probe curl -s -m 5 "http://$ip:30080" | grep -q 'Welcome to nginx' || fail "http://<node>:30080 does not answer with the nginx page"

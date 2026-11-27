#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get svc chat-np -n chat >/dev/null 2>&1 || fail "Service chat-np not found in namespace chat"
ip=$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
probe curl -s -m 5 "http://$ip:30180" | grep -q 'Welcome to nginx' || fail "http://<node>:30180 does not answer with the nginx page"

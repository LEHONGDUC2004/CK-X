#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
ip=$(kubectl get node cluster1-control-plane -o jsonpath='{.status.addresses[?(@.type=="InternalIP")].address}')
node-exec cluster1-control-plane "curl -s --max-time 5 http://$ip:30080/" | grep -qi 'welcome to nginx' && ok "reachable" || fail "no response on $ip:30080"

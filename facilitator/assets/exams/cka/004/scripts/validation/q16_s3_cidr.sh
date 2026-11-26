#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
c=$(kubectl get installation default -o jsonpath='{.spec.calicoNetwork.ipPools[*].cidr}' 2>/dev/null)
echo "$c" | grep -q '10.244.0.0/16' && ok "cidr $c" || fail "ipPools cidr=$c"

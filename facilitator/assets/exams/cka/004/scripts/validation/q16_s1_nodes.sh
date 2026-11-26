#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
nr=$(kubectl get nodes --no-headers 2>/dev/null | awk '$2!="Ready"' | wc -l)
t=$(kubectl get nodes --no-headers 2>/dev/null | wc -l)
[ "$t" -ge 2 ] && [ "$nr" = "0" ] && ok "$t nodes Ready" || fail "$nr of $t nodes not Ready"

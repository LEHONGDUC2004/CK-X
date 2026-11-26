#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
kubectl get ns kube-flannel >/dev/null 2>&1 && fail "Flannel installed (no NetworkPolicy support)"
d=$(kubectl -n calico-system get ds calico-node -o jsonpath='{.status.numberReady}/{.status.desiredNumberScheduled}' 2>/dev/null)
[ -n "$d" ] && [ "${d%/*}" = "${d#*/}" ] && [ "${d%/*}" != "0" ] && ok "calico-node $d" || fail "calico-node ready=$d"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(node-exec cluster2-control-plane 'grep -l "name: legacy$" /etc/kubernetes/manifests/* 2>/dev/null | head -1')
[[ -z $r ]] || fail "the static Pod manifest $r is still on cluster2-control-plane"
kubectl get pod legacy-cluster2-control-plane -n default >/dev/null 2>&1 && fail "the mirror Pod legacy-cluster2-control-plane still exists"
exit 0

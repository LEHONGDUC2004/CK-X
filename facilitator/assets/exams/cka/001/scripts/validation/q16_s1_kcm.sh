#!/bin/bash
. "$(dirname "$0")/_lib.sh"
a=$(node-exec cluster3-control-plane "grep -- '--kubeconfig=' /etc/kubernetes/manifests/kube-controller-manager.yaml | sed 's/.*=//'")
[[ $a == /etc/kubernetes/controller-manager.conf ]] || fail "kube-controller-manager uses kubeconfig '$a'"
for _ in $(seq 1 20); do kubectl -n kube-system get pod kube-controller-manager-cluster3-control-plane -o jsonpath='{.status.containerStatuses[0].ready}' 2>/dev/null | grep -q true && exit 0; sleep 3; done
fail "kube-controller-manager is not ready"

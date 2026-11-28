#!/bin/bash
. "$(dirname "$0")/_lib.sh"
v=$(node-exec cluster2-control-plane "grep -o -- '--kubeconfig=[^ ]*' /etc/kubernetes/manifests/kube-controller-manager.yaml | head -1 | cut -d= -f2")
[[ -n $v && $(node-exec cluster2-control-plane "test -s $v && echo ok") == ok ]] || fail "kube-controller-manager --kubeconfig is '$v', which does not exist"

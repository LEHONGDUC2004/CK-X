#!/bin/bash
. "$(dirname "$0")/_lib.sh"
v=$(node-exec cluster2-control-plane "grep -o -- '--service-account-private-key-file=[^ ]*' /etc/kubernetes/manifests/kube-controller-manager.yaml | head -1 | cut -d= -f2")
[[ -n $v && $(node-exec cluster2-control-plane "test -s $v && echo ok") == ok ]] || fail "kube-controller-manager --service-account-private-key-file is '$v', which does not exist"

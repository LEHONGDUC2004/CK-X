#!/bin/bash
. "$(dirname "$0")/_lib.sh"
v=$(node-exec cluster3-control-plane "grep -o -- '--etcd-cafile=[^ ]*' /etc/kubernetes/manifests/kube-apiserver.yaml | cut -d= -f2")
[[ -n $v && $(node-exec cluster3-control-plane "test -s $v && echo ok") == ok ]] || fail "kube-apiserver --etcd-cafile is '$v', which does not exist"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
v=$(node-exec cluster3-control-plane "grep -o -- '--etcd-servers=[^ ]*' /etc/kubernetes/manifests/kube-apiserver.yaml | head -1 | cut -d= -f2-")
[[ $v == https://127.0.0.1:2379 ]] || fail "kube-apiserver --etcd-servers is '$v' (etcd serves clients on 2379)"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
v=$(node-exec cluster3-control-plane "grep -o -- '--authorization-mode=[^ ]*' /etc/kubernetes/manifests/kube-apiserver.yaml | cut -d= -f2")
[[ $v == Node,RBAC ]] || fail "kube-apiserver --authorization-mode is '$v'"

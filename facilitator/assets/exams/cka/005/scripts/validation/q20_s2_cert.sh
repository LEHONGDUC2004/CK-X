#!/bin/bash
. "$(dirname "$0")/_lib.sh"
v=$(node-exec cluster3-control-plane "grep -o -- '--tls-cert-file=[^ ]*' /etc/kubernetes/manifests/kube-apiserver.yaml | head -1 | cut -d= -f2-")
r=$(node-exec cluster3-control-plane "test -s '$v' && openssl x509 -in '$v' -noout 2>/dev/null && echo ok")
[[ -n $v && $r == ok ]] || fail "kube-apiserver --tls-cert-file is '$v', which does not exist"

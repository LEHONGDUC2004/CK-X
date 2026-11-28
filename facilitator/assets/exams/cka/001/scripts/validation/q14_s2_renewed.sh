#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(node-exec cluster3-control-plane '[ "$(openssl x509 -in /etc/kubernetes/pki/apiserver.crt -noout -serial)" != "$(cat /var/lib/ckx/q14.serial)" ] && echo ok || echo same')
[[ $r == ok ]] || fail "/etc/kubernetes/pki/apiserver.crt was not renewed"

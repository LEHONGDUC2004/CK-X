#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(node-exec cluster2-control-plane 'f=/opt/cka/join.sh; [ -s $f ] || { echo missing; exit; }
h=$(openssl x509 -pubkey -in /etc/kubernetes/pki/ca.crt | openssl rsa -pubin -outform der 2>/dev/null | openssl dgst -sha256 -hex | sed "s/^.* //")
grep -q "kubeadm join" $f && grep -qE -- "--token [a-z0-9]{6}\.[a-z0-9]{16}" $f && grep -q -- "--discovery-token-ca-cert-hash sha256:$h" $f && echo ok || echo wrong')
[[ $r == ok ]] || fail "/opt/cka/join.sh is $r (expected kubeadm join with --token and the CA hash)"

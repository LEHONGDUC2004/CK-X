#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(node-exec cluster3-control-plane 'w=$(grep -o -- "--service-cluster-ip-range=[^ ]*" /etc/kubernetes/manifests/kube-apiserver.yaml | cut -d= -f2); g=$(grep "^service=" /opt/cka/cidrs.txt 2>/dev/null | cut -d= -f2 | tr -d " \r"); [ -n "$g" ] && [ "$g" = "$w" ] && echo ok || echo "$g (expected $w)"')
[[ $r == ok ]] || fail "service CIDR in /opt/cka/cidrs.txt is $r"

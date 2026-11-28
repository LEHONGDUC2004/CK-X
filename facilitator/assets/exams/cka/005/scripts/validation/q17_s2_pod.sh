#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(node-exec cluster3-control-plane 'w=$(grep -o -- "--cluster-cidr=[^ ]*" /etc/kubernetes/manifests/kube-controller-manager.yaml | cut -d= -f2); g=$(grep "^pod=" /opt/cka/cidrs.txt 2>/dev/null | cut -d= -f2 | tr -d " \r"); [ -n "$g" ] && [ "$g" = "$w" ] && echo ok || echo "$g (expected $w)"')
[[ $r == ok ]] || fail "pod CIDR in /opt/cka/cidrs.txt is $r"

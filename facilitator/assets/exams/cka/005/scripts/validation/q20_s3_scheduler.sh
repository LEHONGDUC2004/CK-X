#!/bin/bash
. "$(dirname "$0")/_lib.sh"
v=$(node-exec cluster3-control-plane "grep -o -- '--kubeconfig=[^ ]*' /etc/kubernetes/manifests/kube-scheduler.yaml | head -1 | cut -d= -f2-")
r=$(node-exec cluster3-control-plane "test -s '$v' && echo ok")
[[ -n $v && $r == ok ]] || fail "kube-scheduler --kubeconfig is '$v', which does not exist"

#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
out=$(node-exec cluster3-worker '
  f=/etc/sysctl.d/99-kubernetes-cri.conf; [ -f $f ] || { echo "missing $f"; exit 1; }
  n=$(sed "s/[[:space:]]//g" $f | grep -cxE "net\.ipv4\.ip_forward=1|net\.ipv6\.conf\.all\.forwarding=1|net\.bridge\.bridge-nf-call-iptables=1|net\.bridge\.bridge-nf-call-ip6tables=1")
  echo "$n/4 parameters"; [ "$n" -ge 4 ]') && ok "$out" || fail "$out"

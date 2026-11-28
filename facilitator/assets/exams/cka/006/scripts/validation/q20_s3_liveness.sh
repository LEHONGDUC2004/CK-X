#!/bin/bash
. "$(dirname "$0")/_lib.sh"
# kubeadm v1.35 writes the probe port by name (probe-port = containerPort 6443).
v=$(node-exec cluster3-control-plane "sed -n '/livenessProbe:/,/port:/p' /etc/kubernetes/manifests/kube-apiserver.yaml | awk '/port:/{print \$2}'")
if [[ $v == probe-port ]]; then
    v=$(node-exec cluster3-control-plane "grep -B1 'name: probe-port' /etc/kubernetes/manifests/kube-apiserver.yaml | awk '/containerPort:/{print \$NF}'")
fi
[[ $v == 6443 ]] || fail "the liveness probe of kube-apiserver checks port '$v' (its secure port is 6443)"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
p=$(node-exec cluster3-control-plane "grep -o -- '--enable-admission-plugins=[A-Za-z,]*' /etc/kubernetes/manifests/kube-apiserver.yaml | cut -d= -f2")
[[ ,$p, == *,PodNodeSelector,* && ,$p, == *,NodeRestriction,* ]] || fail "enabled admission plugins are '$p' (expected PodNodeSelector besides NodeRestriction)"
for _ in $(seq 1 20); do kubectl get --raw /readyz >/dev/null 2>&1 && exit 0; sleep 3; done
fail "the API server is not ready"

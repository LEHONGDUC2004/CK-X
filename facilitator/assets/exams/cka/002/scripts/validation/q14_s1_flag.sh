#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=$(node-exec cluster3-control-plane "grep -o -- '--service-node-port-range=[0-9-]*' /etc/kubernetes/manifests/kube-apiserver.yaml")
[[ $f == "--service-node-port-range=30000-33000" ]] || fail "kube-apiserver manifest has '${f:-no service-node-port-range}'"
for _ in $(seq 1 20); do kubectl get --raw /readyz >/dev/null 2>&1 && exit 0; sleep 3; done
fail "the API server is not ready"

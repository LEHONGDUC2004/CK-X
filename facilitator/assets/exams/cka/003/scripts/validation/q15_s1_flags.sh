#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=$(node-exec cluster3-control-plane "grep -oE -- '--kubelet-client-(certificate|key)=[^ ]*' /etc/kubernetes/manifests/kube-apiserver.yaml" | sort | tr '\n' ' ')
[[ $f == "--kubelet-client-certificate=/etc/kubernetes/pki/apiserver-kubelet-client.crt --kubelet-client-key=/etc/kubernetes/pki/apiserver-kubelet-client.key " ]] || fail "kube-apiserver kubelet client flags: $f"
for _ in $(seq 1 20); do kubectl get --raw /readyz >/dev/null 2>&1 && exit 0; sleep 3; done
fail "the API server is not ready"

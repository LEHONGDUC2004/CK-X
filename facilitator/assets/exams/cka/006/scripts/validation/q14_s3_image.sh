#!/bin/bash
. "$(dirname "$0")/_lib.sh"
i=$(node-exec cluster2-control-plane "awk '/image:/{print \$2}' /etc/kubernetes/manifests/kube-controller-manager.yaml")
[[ $i == */kube-controller-manager:v1.35.8 ]] || fail "kube-controller-manager image is '$i'"

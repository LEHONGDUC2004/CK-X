#!/bin/bash
. "$(dirname "$0")/_lib.sh"
i=$(node-exec cluster2-control-plane "awk '/image:/{print \$2}' /etc/kubernetes/manifests/kube-controller-manager.yaml")
[[ $i == */kube-controller-manager:v1.37.0 ]] || fail "kube-controller-manager image is '$i'"

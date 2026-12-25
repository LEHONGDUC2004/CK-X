#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for _ in $(seq 1 12); do v=$(kubectl get node cluster2-worker -o jsonpath='{.status.nodeInfo.kubeletVersion}' 2>/dev/null); [[ $v == v1.37.0 ]] && break; sleep 5; done
[[ $v == v1.37.0 ]] || fail "kubelet of cluster2-worker is $v (expected v1.37.0)"
k=$(node-exec cluster2-worker 'kubeadm version -o short')
[[ $k == v1.37.0 ]] || fail "kubeadm on cluster2-worker is $k (expected v1.37.0)"

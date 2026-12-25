#!/bin/bash
. "$(dirname "$0")/_q13.sh"
flag_ok kube-apiserver --profiling=false && flag_ok kube-controller-manager --profiling=false && flag_ok kube-scheduler --profiling=false && flag_ok etcd --client-cert-auth=true || fail "a control plane component is not fixed and Ready"
n=$(kubectl get nodes --no-headers | grep -vc " Ready")
[[ $n == 0 ]] || fail "a node is not Ready"
exit 0

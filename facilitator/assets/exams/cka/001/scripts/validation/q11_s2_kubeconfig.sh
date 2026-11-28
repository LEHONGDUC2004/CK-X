#!/bin/bash
. "$(dirname "$0")/_lib.sh"
k=/opt/course/11/ana.kubeconfig
[[ -s $k ]] || fail "$k does not exist"
[[ $(kubectl --kubeconfig $k config current-context 2>/dev/null) == ana@cluster2 ]] || fail "the current context of $k is not ana@cluster2"
kubectl --kubeconfig $k config view --raw -o json | ckx_jq -e 'any(.users[]; .user["client-certificate-data"] != null and .user["client-key-data"] != null)' >/dev/null \
    || fail "$k does not embed the client certificate and key"
u=$(kubectl --kubeconfig $k auth whoami -o jsonpath='{.status.userInfo.username}' 2>/dev/null)
[[ $u == ana ]] || fail "$k authenticates as '$u' (expected ana)"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
k=/opt/course/8/deploy-bot.kubeconfig
[[ -s $k ]] || fail "$k does not exist"
[[ $(kubectl --kubeconfig $k config current-context 2>/dev/null) == deploy-bot ]] || fail "the current context of $k is not deploy-bot"
t=$(kubectl get secret deploy-bot-token -n ci8 -o jsonpath='{.data.token}' 2>/dev/null | base64 -d)
kubectl --kubeconfig $k config view --raw -o json | ckx_jq -e --arg t "$t" 'any(.users[]; .user.token==$t)' >/dev/null || fail "$k does not use the token of Secret deploy-bot-token"
u=$(kubectl --kubeconfig $k auth whoami -o jsonpath='{.status.userInfo.username}' 2>/dev/null)
[[ $u == system:serviceaccount:ci8:deploy-bot ]] || fail "$k authenticates as '$u'"

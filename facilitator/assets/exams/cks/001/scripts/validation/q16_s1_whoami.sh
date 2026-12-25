#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/16/auditor.kubeconfig; [[ -s $f ]] || fail "$f missing"
u=$(kubectl --kubeconfig "$f" --request-timeout=20s auth whoami -o jsonpath='{.status.userInfo.username}' 2>&1)
[[ $u == auditor ]] || fail "kubeconfig authenticates as '$u', expected auditor"
exit 0

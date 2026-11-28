#!/bin/bash
. "$(dirname "$0")/_lib.sh"
t=$(node-exec cluster2-control-plane "grep -oE -- '--token [a-z0-9]{6}\.[a-z0-9]{16}' /opt/cka/join.sh 2>/dev/null | head -1 | cut -d' ' -f2")
[[ -n $t ]] || fail "no token in /opt/cka/join.sh"
e=$(kubectl -n kube-system get secret bootstrap-token-${t%%.*} -o jsonpath='{.data.expiration}' 2>/dev/null | base64 -d)
[[ -n $e ]] || fail "token ${t%%.*} does not exist in cluster2 or never expires"
left=$(( $(date -d "$e" +%s) - $(date +%s) ))
[[ $left -le 7200 && $left -ge 6000 ]] || fail "token ${t%%.*} expires in ${left}s (expected about 2 hours)"

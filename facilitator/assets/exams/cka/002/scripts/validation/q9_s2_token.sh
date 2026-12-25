#!/bin/bash
. "$(dirname "$0")/_lib.sh"
t=$(node-exec cluster2-control-plane "grep -oE -- '--token [a-z0-9]{6}\.[a-z0-9]{16}' /opt/cka/join.sh 2>/dev/null | head -1 | cut -d' ' -f2")
[[ -n $t ]] || fail "no token in /opt/cka/join.sh"
e=$(kubectl -n kube-system get secret bootstrap-token-${t%%.*} -o jsonpath='{.data.expiration}' 2>/dev/null | base64 -d)
[[ -n $e ]] || fail "token ${t%%.*} does not exist in cluster2 or never expires"
# Lifetime, not time left: grading may happen long after the token was made.
c=$(kubectl -n kube-system get secret bootstrap-token-${t%%.*} -o jsonpath='{.metadata.creationTimestamp}')
life=$(( $(date -d "$e" +%s) - $(date -d "$c" +%s) ))
[[ $life -ge 7100 && $life -le 7300 ]] || fail "token ${t%%.*} was created to live ${life}s (expected 2 hours)"

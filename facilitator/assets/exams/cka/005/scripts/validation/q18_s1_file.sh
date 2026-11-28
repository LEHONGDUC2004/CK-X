#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(node-exec cluster3-control-plane 'read id pod < /opt/cka/sleeper.txt 2>/dev/null; full=$(cat /var/lib/ckx/q18.id); [ -n "$id" ] && case "$full" in "$id"*) ;; *) echo "id $id"; exit;; esac; [ "$pod" = housekeeping-cluster3-control-plane ] && echo ok || echo "pod $pod"')
[[ $r == ok ]] || fail "/opt/cka/sleeper.txt is wrong ($r)"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
l=$(node-exec cluster3-worker "awk '\$4==\"0A\" && \$2 ~ /:0913\$/' /proc/net/tcp /proc/net/tcp6")
[[ -z $l ]] || fail "TCP 2323 still has a listener"
o=$(node-exec cluster3-worker 'echo "en=$(systemctl is-enabled legacy-stats.socket 2>&1) ac=$(systemctl is-active legacy-stats.socket 2>&1)"; awk '"'"'$4=="0A" && $2 ~ /:0914$/'"'"' /proc/net/tcp /proc/net/tcp6')
[[ $o == *"en=enabled ac=active"* && $o == *:0914* ]] || fail "unrelated legacy-stats.socket (TCP 2324) was touched: $o"
exit 0

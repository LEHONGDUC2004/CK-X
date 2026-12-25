#!/bin/bash
. "$(dirname "$0")/_lib.sh"
l=$(node-exec cluster3-worker "awk '\$4==\"0A\" && \$2 ~ /:0913\$/' /proc/net/tcp /proc/net/tcp6")
[[ -z $l ]] || fail "something still listens on TCP 2323"
exit 0

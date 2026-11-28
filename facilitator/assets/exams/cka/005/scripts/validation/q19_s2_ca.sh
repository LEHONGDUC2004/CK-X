#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(node-exec cluster3-worker 'f=$(awk "/clientCAFile:/{print \$2}" /var/lib/kubelet/config.yaml); [ -n "$f" ] && [ -s "$f" ] && openssl x509 -in "$f" -noout 2>/dev/null && echo ok || echo "$f"')
[[ $r == ok ]] || fail "clientCAFile '$r' does not exist or is no certificate"

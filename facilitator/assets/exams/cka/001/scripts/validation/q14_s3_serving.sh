#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for _ in $(seq 1 10); do
    r=$(node-exec cluster3-control-plane 'f=$(openssl x509 -in /etc/kubernetes/pki/apiserver.crt -noout -serial); s=$(echo | openssl s_client -connect 127.0.0.1:6443 2>/dev/null | openssl x509 -noout -serial 2>/dev/null); [ "$f" != "$(cat /var/lib/ckx/q14.serial)" ] && [ "$s" = "$f" ] && echo ok || echo "file=$f serving=$s"')
    [[ $r == ok ]] && exit 0; sleep 3
done
fail "the API server does not serve the renewed certificate ($r)"

#!/bin/bash
# Q14: remember the current expiry and serial of the apiserver certificate.
node-exec cluster3-control-plane <<'NODE'
mkdir -p /opt/cka /var/lib/ckx; rm -f /opt/cka/apiserver-expiry.txt
kubeadm certs check-expiration 2>/dev/null | awk '$1=="apiserver"{print $2,$3,$4,$5,$6}' > /var/lib/ckx/q14.expiry
openssl x509 -in /etc/kubernetes/pki/apiserver.crt -noout -serial > /var/lib/ckx/q14.serial
NODE
exit 0

#!/bin/bash
node-exec cluster3-control-plane 'mkdir -p /opt/cka /var/lib/ckx; rm -f /opt/cka/ca-expiry.txt; kubeadm certs check-expiration 2>/dev/null | awk "\$1==\"ca\" || \$1==\"etcd-ca\" {print \$1\"=\"\$2\" \"\$3\" \"\$4\" \"\$5\" \"\$6}" > /var/lib/ckx/q18.want'
exit 0

#!/bin/bash
# Q10: remember the setup time so an old snapshot does not count.
node-exec cluster2-control-plane 'mkdir -p /opt/cka /var/lib/ckx; rm -f /opt/cka/etcd-backup.db /opt/cka/etcd-status.txt; date +%s > /var/lib/ckx/q10.start'
exit 0

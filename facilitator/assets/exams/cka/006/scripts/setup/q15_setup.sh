#!/bin/bash
# Q15: remember how often etcd has defragmented so far.
node-exec cluster3-control-plane 'mkdir -p /opt/cka /var/lib/ckx; rm -f /opt/cka/etcd-endpoint.txt; crictl logs $(crictl ps -q --name etcd | head -1) 2>&1 | grep -c "finished defragmenting" > /var/lib/ckx/q15.defrag'
exit 0

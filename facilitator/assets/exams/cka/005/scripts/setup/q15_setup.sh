#!/bin/bash
node-exec cluster3-control-plane 'mkdir -p /opt/cka /var/lib/ckx; rm -f /opt/cka/c3-snapshot.db /opt/cka/members.txt; date +%s > /var/lib/ckx/q15.start'
exit 0

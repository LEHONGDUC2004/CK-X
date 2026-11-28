#!/bin/bash
node-exec cluster3-control-plane 'mkdir -p /opt/cka; rm -f /opt/cka/cidrs.txt'
exit 0

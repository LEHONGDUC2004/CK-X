#!/bin/bash
# Remove an earlier log-reader and wait until its Pod is gone (sleep as PID 1 needs the 30 s grace period).
node-exec cluster3-control-plane 'grep -l "name: log-reader" /etc/kubernetes/manifests/* 2>/dev/null | xargs -r rm -f; for i in $(seq 1 30); do [ -z "$(crictl pods --name log-reader --state ready -q)" ] && break; sleep 2; done'
exit 0

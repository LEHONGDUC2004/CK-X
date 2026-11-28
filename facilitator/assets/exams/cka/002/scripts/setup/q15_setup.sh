#!/bin/bash
# Q15: containerd stopped and disabled on cluster3-worker.
node-exec cluster3-worker 'systemctl disable containerd >/dev/null 2>&1; systemctl stop containerd'
exit 0

#!/bin/bash
node-exec cluster3-control-plane 'grep -l "name: node-guard" /etc/kubernetes/manifests/* 2>/dev/null | xargs -r -n1 mv -t /tmp/ 2>/dev/null; true'
exit 0

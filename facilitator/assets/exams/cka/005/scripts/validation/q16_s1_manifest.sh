#!/bin/bash
. "$(dirname "$0")/_lib.sh"
node-exec cluster3-control-plane 'grep -l "name: log-reader" /etc/kubernetes/manifests/* 2>/dev/null' | grep -q . || fail "no static Pod manifest for log-reader in /etc/kubernetes/manifests of cluster3-control-plane"

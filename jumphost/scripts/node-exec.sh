#!/bin/bash
# ===============================================================================
#  node-exec <node> [command...]
#
#  Run a command (or a script read from stdin) as root on a kind cluster node.
#  Used by setup and validation scripts of node-level CKA/CKS labs.
#
#    node-exec cka2-control-plane 'cat /etc/kubernetes/manifests/etcd.yaml'
#    node-exec cka2-worker <<'EOF'
#    systemctl is-active kubelet
#    EOF
# ===============================================================================
node="$1"; shift
if [ -z "$node" ]; then echo "usage: node-exec <node> [command...]" >&2; exit 2; fi
case "$node" in *[!A-Za-z0-9._-]*) echo "node-exec: bad node name" >&2; exit 2 ;; esac
SSH_OPTS=(-q -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR)
# umask: `docker exec` starts with 0000, a real node has 0022
# k3d (k3s) nodes ship busybox sh only, kind nodes have bash: use bash where the node has it
pick="nsh=sh; docker exec $node sh -c 'command -v bash' >/dev/null 2>&1 && nsh=bash"
if [ $# -gt 0 ]; then
  exec /usr/bin/ssh "${SSH_OPTS[@]}" candidate@k8s-api-server "$pick; docker exec -i $node \$nsh -c $(printf '%q' "umask 022; $*")" </dev/null
else
  exec /usr/bin/ssh "${SSH_OPTS[@]}" candidate@k8s-api-server "$pick; exec docker exec -i $node sh -c \"umask 022; exec \$nsh -s\""
fi

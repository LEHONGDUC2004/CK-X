#!/bin/bash
# ===============================================================================
#  CK-X `ssh` wrapper (installed as /usr/local/bin/ssh, ahead of /usr/bin/ssh)
#
#  Labs built on kind clusters run every Kubernetes node as a container inside
#  the k8s-api-server host. This wrapper makes them reachable exactly like on
#  the real exam:
#
#      ssh cka2-control-plane        # root shell on that node
#      ssh cka2-worker 'systemctl status kubelet'
#
#  Short aliases work for the cluster bound to the current server:
#      controlplane | control-plane | cp | master  -> <cluster>-control-plane
#      node01 | node1 | worker | worker1           -> <cluster>-worker
#      node02 | node2 | worker2                    -> <cluster>-worker2
#
#  Any other host (ckad9999, k8s-api-server, ...) goes straight to OpenSSH.
# ===============================================================================
REAL_SSH=/usr/bin/ssh
SSH_OPTS=(-q -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR)

# Find the destination: first non-option argument (skip options taking values)
args=("$@")
i=0; host=""; rest=()
while [ $i -lt ${#args[@]} ]; do
  a=${args[$i]}
  case "$a" in
    -[BbcDEeFIiJLlmOoPpQRSWw]) i=$((i+2)); continue ;;
    -*) i=$((i+1)); continue ;;
    *) host=$a; rest=("${args[@]:$((i+1))}"); break ;;
  esac
done

h=${host#*@}
case "$h" in
  ""|k8s-api-server|ckad*|jumphost*|localhost|127.*|*.*) exec "$REAL_SSH" "$@" ;;
esac

cluster=""
[ -r /home/candidate/.exam-cluster ] && cluster=$(cat /home/candidate/.exam-cluster 2>/dev/null)
node="$h"
if [ -n "$cluster" ]; then
  case "$h" in
    controlplane|control-plane|cp|master) node="$cluster-control-plane" ;;
    node01|node1|node-1|worker|worker1)   node="$cluster-worker" ;;
    node02|node2|node-2|worker2)          node="$cluster-worker2" ;;
  esac
fi
case "$node" in *[!A-Za-z0-9._-]*) exec "$REAL_SSH" "$@" ;; esac

# k3d (k3s) nodes ship busybox sh only, kind nodes have bash: use bash where the node has it
pick="nsh=sh; docker exec $node sh -c 'command -v bash' >/dev/null 2>&1 && nsh=bash"
if [ ${#rest[@]} -eq 0 ] && [ -t 0 ]; then
  remote="if docker inspect $node >/dev/null 2>&1; then $pick; exec docker exec -it -e TERM=xterm $node \$nsh -l; else exit 222; fi"
  "$REAL_SSH" "${SSH_OPTS[@]}" -t candidate@k8s-api-server "$remote"
elif [ ${#rest[@]} -eq 0 ]; then
  # `ssh node < script.sh` / `cat x | ssh node`: run stdin as a script, like OpenSSH
  remote="if docker inspect $node >/dev/null 2>&1; then $pick; exec docker exec -i $node \$nsh -s; else exit 222; fi"
  "$REAL_SSH" "${SSH_OPTS[@]}" candidate@k8s-api-server "$remote"
else
  joined="${rest[*]}"
  dflags="-i"; [ -t 0 ] && [ -t 1 ] && dflags="-it"
  remote="if docker inspect $node >/dev/null 2>&1; then $pick; exec docker exec $dflags $node \$nsh -lc $(printf '%q' "$joined"); else exit 222; fi"
  if [ "$dflags" = "-it" ]; then
    "$REAL_SSH" "${SSH_OPTS[@]}" -t candidate@k8s-api-server "$remote"
  else
    "$REAL_SSH" "${SSH_OPTS[@]}" candidate@k8s-api-server "$remote"
  fi
fi
rc=$?
if [ $rc -eq 222 ]; then
  # Not a cluster node: behave like plain ssh
  exec "$REAL_SSH" "$@"
fi
exit $rc

#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
out=$(node-exec cluster2-control-plane '
  f=/opt/cka/backup/etcd-snapshot.db; p=/opt/cka/backup/etcd-snapshot-previous.db
  [ -s "$f" ] || { echo "missing $f"; exit 1; }
  [ "$f" -nt "$p" ] || { echo "snapshot is not newer than the previous one"; exit 1; }
  etcdutl snapshot status "$f" -w simple >/dev/null 2>&1 || { echo "not a valid etcd snapshot"; exit 1; }
  echo valid') && ok "$out" || fail "$out"

#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
# Effective host directory = hostPath of the volume mounted at etcd's --data-dir
for i in $(seq 1 12); do
  j=$(kubectl -n kube-system get pod etcd-cluster2-control-plane -o json 2>/dev/null) && break
  sleep 5
done
[ -n "$j" ] || fail "etcd mirror pod not found (API down?)"
hostdir=$(echo "$j" | jq -r '
  . as $p | .spec.containers[0] as $c
  | ($c.command[] | select(startswith("--data-dir=")) | sub("--data-dir=";"")) as $dd
  | [ $c.volumeMounts[] | select(.mountPath as $mp | ($dd + "/") | startswith($mp + "/")) ] | max_by(.mountPath | length) as $m
  | ($p.spec.volumes[] | select(.name == $m.name) | .hostPath.path) + ($dd | ltrimstr($m.mountPath))')
[ "$hostdir" = "/var/lib/etcd-restore" ] || fail "etcd data lives in host directory $hostdir"
node-exec cluster2-control-plane '[ -d /var/lib/etcd-restore/member ]' && ok "etcd uses /var/lib/etcd-restore" || fail "/var/lib/etcd-restore has no etcd member data"

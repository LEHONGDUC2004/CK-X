#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
up=
for i in $(seq 1 12); do
  kubectl get --raw /readyz >/dev/null 2>&1 && kubectl get ns etcd-restore-marker >/dev/null 2>&1 && { up=1; break; }
  sleep 5
done
[ -n "$up" ] || fail "API not ready or namespace etcd-restore-marker missing"
# A kube-apiserver that kept running through the restore keeps serving the newer data from its watch
# cache (lists disagree with gets, controllers stop acting), so it must have started after etcd
t=$(node-exec cluster2-control-plane 'for n in etcd kube-apiserver; do id=$(crictl ps --name "^$n\$" -q | head -1); crictl inspect "$id" 2>/dev/null | jq -r .status.startedAt; done' 2>/dev/null | tr '\n' ' ')
read -r e a <<<"$t"
[ -n "$e" ] && [ -n "$a" ] || fail "cannot read the start times of etcd and kube-apiserver"
[ "$(date -d "$a" +%s%N)" -gt "$(date -d "$e" +%s%N)" ] \
  || fail "kube-apiserver (started $a) still runs on its cache from before the restore (etcd started $e)"
# A kubelet that stopped a Pod when the restored data showed it unscheduled will not start that
# Pod UID again until it restarts, so every kubelet must have been restarted after the restore
for n in cluster2-control-plane cluster2-worker; do
  k=$(node-exec "$n" 'systemctl show kubelet -p ActiveEnterTimestamp --value' 2>/dev/null)
  [ -n "$k" ] && [ "$(date -d "$k" +%s)" -gt "$(date -d "$e" +%s)" ] \
    || fail "kubelet on $n (started ${k:-?}) was not restarted after the restore (etcd started $e)"
done
ok "restored, kube-apiserver and both kubelets restarted after etcd"

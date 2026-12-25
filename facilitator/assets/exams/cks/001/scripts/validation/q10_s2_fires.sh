#!/bin/bash
. "$(dirname "$0")/_lib.sh"
W=cluster2-worker
p=ckx-pm-$RANDOM # runs apk more than once: Falco may not know a new container's Pod name yet
kubectl -n apps run $p --image=alpine:3.20 --restart=Never --overrides='{"spec":{"nodeName":"cluster2-worker"}}' \
  --command -- sh -c 'for i in 1 2 3 4 5 6; do sleep 5; apk --version; done; sleep 60' >/dev/null 2>&1 || fail "could not start probe Pod"
line=
for i in $(seq 1 30); do
  line=$(node-exec $W "journalctl -u falco-modern-bpf --since '5 min ago' --no-pager 2>/dev/null | grep 'PKGMGR' | grep 'pod=$p ' | head -1")
  [[ -n $line ]] && break
  sleep 3
done
kubectl -n apps delete pod $p --now --wait=false >/dev/null 2>&1
[[ -n $line ]] || fail "Falco logged no PKGMGR event for apk run in Pod $p"
[[ $line =~ PKGMGR\ time=[^\ ]+\ ns=apps\ pod=$p\ proc=apk\ cmd=apk\ --version ]] || fail "event not in the required format: $line"
exit 0

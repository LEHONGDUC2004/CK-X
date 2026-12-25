#!/bin/bash
. "$(dirname "$0")/_lib.sh"
out=$(node-exec cluster2-worker '
  id deploy >/dev/null 2>&1 || { echo "user deploy was removed"; exit 1; }
  visudo -c >/dev/null 2>&1 || { echo "sudoers has a syntax error"; exit 1; }
  t() { su -s /bin/bash deploy -c "sudo -n -l $*" >/dev/null 2>&1; }
  t systemctl restart kubelet || { echo "deploy can no longer run: systemctl restart kubelet (without a password)"; exit 1; }
  for c in "id" "cat /etc/shadow" "systemctl restart containerd" "systemctl stop kubelet" "systemctl restart kubelet now"; do
    t $c && { echo "deploy may still run: $c"; exit 1; }
  done
  echo ok')
[ "$out" = "ok" ] && ok "deploy limited to systemctl restart kubelet" || fail "$out"

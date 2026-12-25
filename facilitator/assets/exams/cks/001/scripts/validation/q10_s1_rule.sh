#!/bin/bash
. "$(dirname "$0")/_lib.sh"
W=cluster2-worker
[[ $(node-exec $W 'systemctl is-active falco-modern-bpf') == active ]] || fail "falco-modern-bpf is not running on $W"
files=$(node-exec $W "grep -rl 'PKGMGR' /etc/falco --include='*.yaml' 2>/dev/null")
[[ -n $files ]] || fail "no Falco rules file under /etc/falco contains a PKGMGR rule"
for f in $files; do
  node-exec $W "falco -c /etc/falco/falco.yaml -V /etc/falco/falco_rules.yaml -V $f >/dev/null 2>&1" || fail "falco -V rejects $f"
done
exit 0

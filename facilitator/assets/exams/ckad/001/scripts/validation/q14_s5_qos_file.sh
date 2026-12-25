#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/14/qos.txt
[[ -f $f ]] || fail "$f not found"
head -1 "$f" | grep -qE '^NAME[[:space:]]+QOS[[:space:]]*$' || fail "$f: first line must be the header 'NAME QOS'"
got=$(tail -n +2 "$f" | awk 'NF{print $1, $2}' | sort)
want=$(kubectl get pods -n team -o json | jq -r '.items[] | "\(.metadata.name) \(.status.qosClass)"' | sort)
for p in old-cron probe steady; do grep -q "^$p " <<<"$want" || fail "Pod $p is missing from namespace team"; done
[[ $got == "$want" ]] || fail "$f lists: ${got//$'\n'/, } (expected: ${want//$'\n'/, })"

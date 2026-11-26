#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
f=/home/candidate/high-cpu-pod.txt
[ -s "$f" ] || fail "missing $f"
v=$(tr -d '[:space:]' < "$f")
[ "$v" = "stress-b" ] || [ "$v" = "pod/stress-b" ] && ok "$v" || fail "file contains '$v'"

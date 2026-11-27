#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/11/nodes.txt
head -1 "$f" 2>/dev/null | grep -q 'CPU(cores)' || fail "$f does not hold kubectl top node output"
for n in $(kubectl get nodes -o jsonpath='{.items[*].metadata.name}'); do grep -q "^$n " "$f" || fail "$f does not list node $n"; done

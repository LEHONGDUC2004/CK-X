#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for _ in $(seq 1 6); do
    r=$(probe curl -s -m 5 http://orders.orders6); rc=$?
    [[ $rc == 2 ]] && fail "check pod could not run"
    [[ $r == orders-ok ]] && exit 0; sleep 5
done
fail "http://orders.orders6 returns '$r' (expected orders-ok)"

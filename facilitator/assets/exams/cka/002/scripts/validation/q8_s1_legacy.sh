#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for _ in $(seq 1 10); do
    r=$(probe nslookup db.legacy.internal); rc=$?
    [[ $rc == 2 ]] && fail "check pod could not run"
    [[ $r == *"Address"*"10.20.30.40"* ]] && exit 0; sleep 6
done
fail "db.legacy.internal does not resolve to 10.20.30.40: $(tail -2 <<<"$r" | tr '\n' ' ')"

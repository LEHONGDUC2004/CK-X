#!/bin/bash
. "$(dirname "$0")/_lib.sh"
need_corp_forward
for _ in $(seq 1 10); do
    r=$(probe nslookup api.corp.internal); rc=$?
    [[ $rc == 2 ]] && fail "check pod could not run"
    [[ $r == *"Address"*"10.1.2.3"* ]] && exit 0; sleep 6
done
fail "api.corp.internal does not resolve to 10.1.2.3: $(tail -2 <<<"$r" | tr '\n' ' ')"

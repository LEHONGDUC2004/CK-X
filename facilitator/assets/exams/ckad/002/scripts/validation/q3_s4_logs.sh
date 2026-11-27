#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for _ in $(seq 1 10); do
    for p in $(live_pods logger logging); do
        kubectl logs "$p" -n logging -c log-shipper --tail=5 2>/dev/null | grep -q 'order processed' && exit 0
    done
    sleep 3
done
fail "Logs of container log-shipper do not show the application log lines"

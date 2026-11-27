#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get svc ledger-headless -n ledger >/dev/null 2>&1 || fail "Service ledger-headless not found in namespace ledger"
want=$(kubectl get pods -n ledger -l app=ledger -o jsonpath='{range .items[*]}{.status.podIP}{"\n"}{end}' | sort)
p=$(live_pods ledger ledger | head -1)
for _ in $(seq 1 10); do
    got=$(kubectl exec "$p" -n ledger -- nslookup ledger-headless.ledger.svc.cluster.local 2>/dev/null | awk '/^Address: /{print $2}' | grep -v ':' | sort)
    [[ -n $got && $got == "$want" ]] && exit 0
    sleep 3
done
fail "DNS name ledger-headless does not resolve to the two ledger Pod IPs"

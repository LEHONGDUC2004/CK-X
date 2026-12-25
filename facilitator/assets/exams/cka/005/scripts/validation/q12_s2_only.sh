#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get networkpolicy default-deny -n apps12 >/dev/null 2>&1 || fail "NetworkPolicy default-deny was deleted"
bash "$(dirname "$0")/q12_s1_scrape.sh" >/dev/null || fail "the monitoring traffic is not let in yet"
ip=$(kubectl get pod api -n apps12 -o jsonpath='{.status.podIP}')
[[ $(kubectl get networkpolicy -n apps12 -o name | wc -l) -ge 2 ]] || fail "no NetworkPolicy allows the monitoring traffic"
[[ $(kubectl exec client -n monitoring12 -- curl -s -m 4 "http://$ip:80/" 2>/dev/null) == api-ok ]] && fail "the monitoring client can also reach port 80"
[[ $(kubectl exec client -n other12 -- curl -s -m 4 "http://$ip:9100/" 2>/dev/null) == metrics-ok ]] && fail "Pods of other namespaces can reach port 9100"
exit 0

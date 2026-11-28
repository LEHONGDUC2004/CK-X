#!/bin/bash
. "$(dirname "$0")/_lib.sh"
ip=$(kubectl get pod api -n apps12 -o jsonpath='{.status.podIP}')
for _ in 1 2 3; do [[ $(kubectl exec client -n monitoring12 -- curl -s -m 5 "http://$ip:9100/" 2>/dev/null) == metrics-ok ]] && exit 0; sleep 3; done
fail "the monitoring client cannot reach api:9100"

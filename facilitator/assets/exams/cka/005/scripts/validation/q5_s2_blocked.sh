#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get networkpolicy no-metadata -n crawl5 >/dev/null 2>&1 || fail "NetworkPolicy no-metadata not found in namespace crawl5"
pub=$(kubectl get pod public -n cloud5 -o jsonpath='{.status.podIP}')
[[ $(kubectl exec crawler -n crawl5 -- curl -s -m 5 -o /dev/null -w '%{http_code}' "http://$pub/" 2>/dev/null) == 200 ]] || fail "crawler cannot reach other Pods either"
ip=$(kubectl get pod metadata -n cloud5 -o jsonpath='{.status.podIP}')
pod_ready metadata cloud5 || fail "Pod metadata is not running"
[[ $(kubectl exec crawler -n crawl5 -- curl -s -m 4 -o /dev/null -w '%{http_code}' "http://$ip/" 2>/dev/null) == 200 ]] && fail "crawler can still reach Pod metadata ($ip)"
exit 0

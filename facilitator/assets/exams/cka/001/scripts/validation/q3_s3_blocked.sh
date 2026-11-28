#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get networkpolicy checkout-egress -n pay >/dev/null 2>&1 || fail "NetworkPolicy checkout-egress not found in namespace pay"
ip=$(kubectl get pod ext -n other -o jsonpath='{.status.podIP}'); [[ -n $ip ]] || fail "Pod ext not found"
pod_ready ext other || fail "Pod ext is not ready"
r=$(kubectl exec checkout -n pay -- curl -s -m 4 -o /dev/null -w '%{http_code}' "http://$ip/" 2>/dev/null)
[[ $r == 200 ]] && fail "checkout can still reach Pods outside namespace bank"
exit 0

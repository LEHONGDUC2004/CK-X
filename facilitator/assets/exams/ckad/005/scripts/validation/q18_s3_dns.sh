#!/bin/bash
. "$(dirname "$0")/_lib.sh"
n=$(kubectl get networkpolicy client-egress -n edge -o json 2>/dev/null) || fail "NetworkPolicy client-egress was deleted"
jq -e '.spec.podSelector.matchLabels.app=="client" and ((.spec.policyTypes // [])|index("Egress"))' <<<"$n" >/dev/null || fail "NetworkPolicy client-egress no longer restricts the egress of client"
kubectl get pod client -n edge >/dev/null 2>&1 || fail "Pod client not found in namespace edge"
ok=0; for _ in 1 2 3; do kubectl exec client -n edge -- nslookup kubernetes.default.svc.cluster.local >/dev/null 2>&1 && { ok=1; break; }; sleep 3; done
[[ $ok == 1 ]] || fail "client cannot resolve DNS names"
r=$(kubectl exec client -n edge -- curl -s -m 4 -o /dev/null -w '%{http_code}' https://kubernetes.default.svc/healthz -k 2>/dev/null)
[[ $r =~ ^[1-5] ]] && fail "client can reach the API server, its egress is no longer restricted"
pod_ready other core || fail "Pod other in namespace core is not ready"
ip=$(kubectl get pod other -n core -o jsonpath='{.status.podIP}'); [[ -n $ip ]] || fail "Pod other in namespace core has no IP"
r=$(kubectl exec client -n edge -- curl -s -m 4 "http://$ip:8080/" 2>/dev/null)
[[ $r == core-api-ok ]] && fail "client can reach Pods other than the api Pods"
exit 0

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
n=$(kubectl get networkpolicy no-metadata -n crawl5 -o json 2>/dev/null) || fail "NetworkPolicy no-metadata not found in namespace crawl5"
jq -e '(.spec.policyTypes // [])|index("Egress")' <<<"$n" >/dev/null || fail "no-metadata does not restrict egress"
ip=$(kubectl get pod public -n cloud5 -o jsonpath='{.status.podIP}')
[[ $(kubectl exec crawler -n crawl5 -- curl -s -m 5 -o /dev/null -w '%{http_code}' "http://$ip/" 2>/dev/null) == 200 ]] || fail "crawler cannot reach Pod public ($ip)"
# an address outside the Pod network: the API server on the control-plane node, any HTTP status will do
nip=$(kubectl get nodes -l node-role.kubernetes.io/control-plane -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
[[ $(kubectl exec crawler -n crawl5 -- curl -sk -m 5 -o /dev/null -w '%{http_code}' "https://$nip:6443/" 2>/dev/null) =~ ^[1-5] ]] || fail "crawler cannot reach addresses outside the Pod network ($nip:6443)"
kubectl exec crawler -n crawl5 -- nslookup kubernetes.default.svc.cluster.local >/dev/null 2>&1 || fail "DNS does not work from crawler"

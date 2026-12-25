#!/bin/bash
. "$(dirname "$0")/_lib.sh"
np=$(kubectl get networkpolicy api-policy -n netpol -o json 2>/dev/null) || fail "NetworkPolicy api-policy not found in namespace netpol"
jq -e 'def app($v): .matchLabels.app == $v or any(.matchExpressions[]?; .key=="app" and .operator=="In" and .values==[$v]);
  def peer($v): .ipBlock == null and .podSelector != null and (.podSelector | app($v)) and (.namespaceSelector == null or .namespaceSelector.matchLabels == {"kubernetes.io/metadata.name":"netpol"});
  .spec.ingress | length > 0 and all(.[]; (.from|length) > 0 and all(.from[]; peer("frontend"))
    and (.ports|length) > 0 and all(.ports[]; (.protocol // "TCP")=="TCP" and .port==8080 and (.endPort // 8080)==8080))' <<<"$np" >/dev/null || fail "api-policy must allow ingress only from the frontend Pod on TCP 8080"
kubectl exec frontend -n netpol -- wget -qO- -T 3 http://api:8080 2>/dev/null | grep -q api-ok || fail "frontend cannot reach api on port 8080"
ip=$(kubectl get pod api -n netpol -o jsonpath='{.status.podIP}')
r=$(probe curl -s -m 3 "http://$ip:8080") || fail "Check could not run its test Pod (try grading again)"
[[ $r != *api-ok* ]] || fail "Pods other than frontend can reach api on port 8080"

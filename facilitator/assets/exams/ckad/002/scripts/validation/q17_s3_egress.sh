#!/bin/bash
. "$(dirname "$0")/_lib.sh"
np=$(kubectl get networkpolicy api-policy -n netpol -o json 2>/dev/null) || fail "NetworkPolicy api-policy not found in namespace netpol"
jq -e 'def app($v): .matchLabels.app == $v or any(.matchExpressions[]?; .key=="app" and .operator=="In" and .values==[$v]);
  def peer($v): .ipBlock == null and .podSelector != null and (.podSelector | app($v)) and (.namespaceSelector == null or .namespaceSelector.matchLabels == {"kubernetes.io/metadata.name":"netpol"});
  def dns: (.port==53 or .port=="dns" or .port=="dns-tcp") and (.endPort // 53)==53;
  all(.spec.egress[]?; (.ports|length) > 0 and (all(.ports[]; dns)
    or ((.to|length) > 0 and all(.to[]; peer("db"))
        and all(.ports[]; dns or ((.protocol // "TCP")=="TCP" and .port==5432 and (.endPort // 5432)==5432)))))' <<<"$np" >/dev/null || fail "api-policy must allow egress only to the db Pod on TCP 5432, and DNS"
db=$(kubectl get pod db -n netpol -o jsonpath='{.status.podIP}')
ok=0; for _ in 1 2 3 4 5; do kubectl exec api -n netpol -- nc -z -w 3 "$db" 5432 >/dev/null 2>&1 && { ok=1; break; }; sleep 3; done # postgres needs a moment after a restart
[[ $ok == 1 ]] || fail "api cannot reach db on port 5432"
k=$(kubectl get svc kubernetes -n default -o jsonpath='{.spec.clusterIP}')
kubectl exec api -n netpol -- nc -z -w 3 "$k" 443 >/dev/null 2>&1 && fail "api can reach destinations other than db and DNS (egress is not restricted)"
exit 0

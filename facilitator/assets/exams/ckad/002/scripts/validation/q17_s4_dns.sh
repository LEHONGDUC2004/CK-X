#!/bin/bash
. "$(dirname "$0")/_lib.sh"
np=$(kubectl get networkpolicy api-policy -n netpol -o json 2>/dev/null) || fail "NetworkPolicy api-policy not found in namespace netpol"
jq -e 'def dns($p): any(.spec.egress[]?; (.ports|length)==0 or any(.ports[]; (.protocol // "TCP")==$p and (.port==null or .port==53 or .port=="dns" or .port=="dns-tcp")));
  dns("UDP") and dns("TCP")' <<<"$np" >/dev/null || fail "api-policy does not allow DNS on both UDP and TCP"
kubectl exec api -n netpol -- timeout 8 nslookup db.netpol.svc.cluster.local >/dev/null 2>&1 || fail "api cannot resolve DNS names"

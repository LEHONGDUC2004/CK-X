#!/bin/bash
. "$(dirname "$0")/_lib.sh"
np=$(kubectl get networkpolicy client-egress -n frontend -o json 2>/dev/null) || fail "NetworkPolicy client-egress not found in namespace frontend"
jq -e 'def dns($p): any(.spec.egress[]?; (.ports|length)==0 or any(.ports[]; (.protocol // "TCP")==$p and (.port==null or .port==53 or .port=="dns" or .port=="dns-tcp")));
  dns("UDP") and dns("TCP")' <<<"$np" >/dev/null || fail "client-egress does not allow DNS on both UDP and TCP"
kubectl wait --for=condition=Ready pod/client -n frontend --timeout=60s >/dev/null 2>&1
kubectl exec client -n frontend -- timeout 8 nslookup api.backend.svc.cluster.local >/dev/null 2>&1 || fail "client cannot resolve DNS names"

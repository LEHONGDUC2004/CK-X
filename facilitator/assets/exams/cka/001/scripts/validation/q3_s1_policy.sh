#!/bin/bash
. "$(dirname "$0")/_lib.sh"
n=$(kubectl get networkpolicy checkout-egress -n pay -o json 2>/dev/null) || fail "NetworkPolicy checkout-egress not found in namespace pay"
jq -e '.spec.podSelector.matchLabels.app=="checkout" and ((.spec.policyTypes // [])|index("Egress"))' <<<"$n" >/dev/null || fail "checkout-egress does not restrict the egress of Pods app=checkout"
jq -e 'any(.spec.egress[]?; (.to // [])==[] and (.ports // [])==[])' <<<"$n" >/dev/null && fail "checkout-egress allows all egress"
jq -e '
  def sel(s; k; v): s | .matchLabels[k]==v or any(.matchExpressions[]?; .key==k and .operator=="In" and .values==[v]);
  [.spec.egress[]? | select((.ports//[])==[] or any(.ports[]; .port|IN(53,"dns","dns-tcp")|not))] as $r
  | ($r|length)>0 and all($r[]; ((.ports//[])|length)>0 and all(.ports[]; .port==8080 and (.protocol//"TCP")=="TCP") and ((.to//[])|length)>0
      and all(.to[]; sel(.namespaceSelector; "kubernetes.io/metadata.name"; "bank") and sel(.podSelector; "app"; "ledger")))' <<<"$n" >/dev/null \
    || fail "egress is wider than app=ledger in bank on 8080"
exit 0

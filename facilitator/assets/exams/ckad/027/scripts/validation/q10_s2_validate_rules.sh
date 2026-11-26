#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
r=$(kubectl -n drill-net get networkpolicy db-allow -o json 2>/dev/null | jq -c ".spec.ingress[0]")
[ -n "$r" ] && [ "$r" != "null" ] || { echo "ERR: NetworkPolicy db-allow not found or has no ingress rule"; exit 1; }
echo "$r" | jq -e "(.ports == [{\"port\":5432,\"protocol\":\"TCP\"}]) and (.from | length == 2)
 and ([.from[] | select(.podSelector.matchLabels == {\"role\":\"api\"} and (.namespaceSelector == null or .namespaceSelector == {\"matchLabels\":{\"kubernetes.io/metadata.name\":\"drill-net\"}}))] | length == 1)
 and ([.from[] | select(.namespaceSelector.matchLabels == {\"purpose\":\"monitoring\"} and (.podSelector == null or .podSelector == {}))] | length == 1)" >/dev/null || { echo "ERR: rule must be: from [podSelector role=api] OR [namespaceSelector purpose=monitoring], ports TCP 5432. Got $r"; exit 1; }
echo "OK"; exit 0

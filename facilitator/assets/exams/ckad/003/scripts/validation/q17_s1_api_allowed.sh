#!/bin/bash
. "$(dirname "$0")/_lib.sh"
np=$(kubectl get networkpolicy client-egress -n frontend -o json 2>/dev/null) || fail "NetworkPolicy client-egress not found in namespace frontend"
api_reachable || fail "client cannot reach the api Pod in backend on port 8080"
# every rule that is not DNS only must go to the api Pods in backend, TCP 8080
rules='def dns: .port==53 or .port=="dns" or .port=="dns-tcp"; [.spec.egress[]? | select(((.ports|length)>0 and all(.ports[]; dns)) | not)]'
jq -e "$rules"' | all(.[]; (.to|length)>0 and all(.to[]; .ipBlock==null) and (.ports|length)>0 and any(.ports[]; .port==8080)
  and all(.ports[]; dns or ((.protocol // "TCP")=="TCP" and .port==8080 and (.endPort // 8080)==8080)))' <<<"$np" >/dev/null || fail "The rule to the api must allow only TCP port 8080"
while IFS= read -r peer; do
    ns=$(jq '.namespaceSelector // {}' <<<"$peer" | selector_str)
    pod=$(jq '.podSelector // {}' <<<"$peer" | selector_str)
    [[ -n $ns && $(kubectl get ns -l "$ns" -o jsonpath='{.items[*].metadata.name}') == backend ]] || fail "The rule to the api must select only namespace backend"
    [[ -n $pod && $(kubectl get pods -n backend -l "$pod" -o jsonpath='{.items[*].metadata.name}') == api ]] || fail "The rule to the api must select only Pods with app=api"
done < <(jq -c "$rules"' | .[].to[]?' <<<"$np")

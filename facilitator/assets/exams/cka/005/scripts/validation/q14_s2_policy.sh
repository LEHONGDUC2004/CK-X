#!/bin/bash
. "$(dirname "$0")/_lib.sh"
n=$(kubectl -n kube-system get networkpolicy dns-lockdown -o json 2>/dev/null) || fail "NetworkPolicy dns-lockdown was deleted"
jq -e '.spec.podSelector.matchLabels["k8s-app"]=="kube-dns" and any(.spec.ingress[]?; ((.from // [])==[] or any(.from[]; .namespaceSelector != null and ((.namespaceSelector.matchLabels // {})|length)==0 and ((.namespaceSelector.matchExpressions // [])|length)==0 and .podSelector==null)) and any(.ports[]?; (.port|tostring)=="53"))' <<<"$n" >/dev/null \
    || fail "dns-lockdown does not let Pods of every namespace reach port 53"

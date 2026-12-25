#!/bin/bash
. "$(dirname "$0")/_lib.sh"
n=$(kubectl -n kube-system get networkpolicy -o json 2>/dev/null)
jq -e 'any(.items[]?; .metadata.name=="dns-lockdown")' <<<"${n:-null}" >/dev/null || fail "NetworkPolicy dns-lockdown was deleted"
l=$(kubectl -n kube-system get deploy coredns -o json | jq -c '.spec.template.metadata.labels')
ns=$(kubectl get ns -o json | jq -c '[.items[].metadata | select(.name != "ckx-check") | {name, labels}]')
[[ -n $l && -n $ns ]] || fail "cannot read the CoreDNS labels or the namespaces"
# Policies add up: every namespace needs UDP 53 from some policy that selects CoreDNS (none selecting = open)
jq -e --argjson l "$l" --argjson ns "$ns" '
  def matches($l): (. // {}) as $s
    | all(($s.matchLabels // {}) | to_entries[]; $l[.key] == .value)
      and all($s.matchExpressions[]?; .key as $k | .operator as $o | (.values // []) as $v
        | if $o == "In" then any($v[]; . == $l[$k])
          elif $o == "NotIn" then all($v[]; . != $l[$k])
          elif $o == "Exists" then ($l | has($k))
          else ($l | has($k) | not) end);
  def empty_selector: ((.matchLabels // {}) | length) == 0 and ((.matchExpressions // []) | length) == 0;
  def dns: (.ports // []) == [] or any(.ports[]; (.protocol // "TCP") == "UDP"
    and (.port == null or .port == "dns" or ((.port | type) == "number" and .port <= 53 and (.endPort // .port) >= 53)));
  def admits($name; $nl): (.from // []) == [] or any(.from[];
    if .ipBlock != null then .ipBlock.cidr == "0.0.0.0/0" and ((.ipBlock.except // []) | length) == 0
    elif .podSelector != null and (.podSelector | empty_selector | not) then false
    elif .namespaceSelector != null then (.namespaceSelector | matches($nl))
    else $name == "kube-system" end);
  [.items[].spec | select((.podSelector | matches($l)) and ((.policyTypes // ["Ingress"]) | index("Ingress") != null))] as $p
  | ($p | length) == 0 or all($ns[]; .name as $name | .labels as $nl | any($p[].ingress[]?; dns and admits($name; $nl)))
  ' <<<"$n" >/dev/null || fail "the NetworkPolicies of kube-system do not let Pods of every namespace query DNS on port 53"

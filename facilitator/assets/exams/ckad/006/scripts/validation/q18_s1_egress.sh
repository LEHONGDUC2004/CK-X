#!/bin/bash
. "$(dirname "$0")/_lib.sh"
n=$(kubectl get networkpolicy ui-egress -n web18 -o json 2>/dev/null) || fail "NetworkPolicy ui-egress was deleted"
jq -e '.spec.podSelector.matchLabels.app=="ui" and ((.spec.policyTypes // [])|index("Egress"))' <<<"$n" >/dev/null || fail "ui-egress no longer restricts the egress of ui"
# DNS rules are graded by s3, so the two faults stay independent.
jq -e '
  def dns: ((.ports // [])|length)>0 and all(.ports[]; .port|IN(53,"dns","dns-tcp"));
  def only(k; v): ((.to // [])|length)>0 and all(.to[]; ((.namespaceSelector.matchLabels // {})|length)>0 and .podSelector.matchLabels[k]==v);
  [.spec.egress[]? | select(dns|not)] as $r
  | all($r[]; only("app";"store") or only("k8s-app";"kube-dns"))
    and any($r[]; only("app";"store") and (((.ports // [])|length)==0 or any(.ports[]; (.port|tostring)=="8080")))' <<<"$n" >/dev/null \
    || fail "ui-egress must allow TCP 8080 to the store Pods and nothing else besides DNS"

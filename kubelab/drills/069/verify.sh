#!/usr/bin/env bash
set -euo pipefail
[[ $(kubectl config current-context) == cka-drills ]] || { echo 'Cần context cka-drills'; exit 1; }
k(){ kubectl -n cka-drills "$@"; }
k get networkpolicy/guard -o json | jq -e --argjson want '{"apiVersion":"networking.k8s.io/v1","kind":"NetworkPolicy","metadata":{"name":"guard"},"spec":{"podSelector":{"matchLabels":{"app":"api"}},"policyTypes":["Egress"],"egress":[{"to":[{"namespaceSelector":{"matchLabels":{"kubernetes.io/metadata.name":"kube-system"}}}],"ports":[{"protocol":"UDP","port":53}]}]}}' 'def fits($w):
 . as $got |
 if ($w|type)=="object" then (type=="object" and all($w|keys[]; . as $key | ($got|has($key)) and ($got[$key]|fits($w[$key]))))
 elif ($w|type)=="array" then (type=="array" and ($w|length)==length and
 (if all($w[];type=="string") then ($w|sort)==sort else all($w|keys[];. as $key|($got[$key]|fits($w[$key]))) end))
 else .==$w end;
fits($want) and (.metadata.deletionTimestamp==null)
 and ((.spec.ingress//[])==($want.spec.ingress//[])) and ((.spec.egress//[])==($want.spec.egress//[])) and (.spec.podSelector==$want.spec.podSelector)' >/dev/null
echo PASS

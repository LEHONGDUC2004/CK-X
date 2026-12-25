#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get networkpolicy no-dev -n svc5 >/dev/null 2>&1 || fail "NetworkPolicy no-dev not found in namespace svc5"
kubectl get networkpolicy no-dev -n svc5 -o json | jq -e '.spec.podSelector | ((.matchLabels // {})|length)==0 and ((.matchExpressions // [])|length)==0' >/dev/null || fail "no-dev does not select all Pods of svc5"
ip=$(kubectl get pod web -n svc5 -o jsonpath='{.status.podIP}')
[[ $(kubectl exec client -n qa5 -- curl -s -m 5 -o /dev/null -w '%{http_code}' "http://$ip/" 2>/dev/null) == 200 ]] || fail "namespace qa5 (env=qa) cannot reach svc5"
r=$(probe curl -s -m 5 -o /dev/null -w '%{http_code}' "http://$ip/"); [[ $? == 2 ]] && fail "check pod could not run"
[[ $r == 200 ]] || fail "a namespace without env label cannot reach svc5"

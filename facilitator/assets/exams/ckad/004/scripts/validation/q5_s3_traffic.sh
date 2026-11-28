#!/bin/bash
. "$(dirname "$0")/_lib.sh"
s=$(kubectl get svc shop -n shop -o json 2>/dev/null) || fail "Service shop not found in namespace shop"
jq -e '.spec.selector=={"app":"shop"} and (.spec.ports|length)==1 and .spec.ports[0].port==80' <<<"$s" >/dev/null || fail "Service shop was changed (selector $(jq -c .spec.selector <<<"$s"))"
r=$(probe sh -c 'for i in $(seq 1 40); do curl -s -m 3 http://shop.shop/; echo; done') || fail "check pod could not run"
grep -q 'shop v1' <<<"$r" || fail "no response from shop v1 through Service shop"
grep -q 'shop v2' <<<"$r" || fail "no response from shop v2 through Service shop"

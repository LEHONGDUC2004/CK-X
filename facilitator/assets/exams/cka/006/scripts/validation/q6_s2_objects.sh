#!/bin/bash
. "$(dirname "$0")/_lib.sh"
w=$(kubectl get widgets.v2.app.example.com w2 -n crd6 -o json 2>/dev/null) || fail "Widget w2 not found in API version v2"
jq -e '.spec.size==3 and .spec.color=="blue"' <<<"$w" >/dev/null || fail "w2 has spec $(jq -c .spec <<<"$w")"
kubectl get widgets.v1.app.example.com w1 -n crd6 >/dev/null 2>&1 || fail "w1 cannot be read with API version v1 any more"

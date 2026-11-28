#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get networkpolicy checkout-egress -n pay -o json 2>/dev/null | ckx_jq -e '(.spec.policyTypes // [])|index("Egress")' >/dev/null || fail "NetworkPolicy checkout-egress does not restrict egress"
for _ in 1 2 3; do
    r=$(kubectl exec checkout -n pay -- curl -s -m 5 http://ledger.bank 2>/dev/null)
    [[ $r == ledger-ok ]] && exit 0; sleep 3
done
fail "curl http://ledger.bank from checkout returns '$r' (expected ledger-ok; is DNS allowed?)"

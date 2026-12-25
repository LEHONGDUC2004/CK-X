#!/bin/bash
. "$(dirname "$0")/_lib.sh"
ip=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.clusterIP}' 2>/dev/null); [[ -n $ip ]] || fail "no ingress controller service"
for i in 1 2 3 4 5 6; do
  out=$(probe curl -skv -m 8 --resolve shop.secure.local:443:$ip https://shop.secure.local/ 2>&1) || fail "probe did not run"
  [[ $out == *"subject: CN=shop.secure.local"* && $out == *"HTTP/"*" 200"* ]] && exit 0
  sleep 5
done
fail "HTTPS did not return 200 with the shop.secure.local certificate: $(echo "$out" | grep -E 'subject:|HTTP/' | head -3 | tr '\n' ' ')"

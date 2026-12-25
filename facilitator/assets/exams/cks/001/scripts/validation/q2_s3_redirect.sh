#!/bin/bash
. "$(dirname "$0")/_lib.sh"
ip=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.spec.clusterIP}' 2>/dev/null); [[ -n $ip ]] || fail "no ingress controller service"
for i in 1 2 3 4 5 6; do
  out=$(probe curl -si -m 8 --resolve shop.secure.local:80:$ip http://shop.secure.local/ 2>&1) || fail "probe did not run"
  [[ $out == HTTP/*" 308"* ]] && grep -qi '^location: https://shop.secure.local' <<<"$out" && exit 0
  sleep 5
done
fail "HTTP did not answer 308 to https://shop.secure.local: $(echo "$out" | head -3 | tr '\r\n' '  ')"

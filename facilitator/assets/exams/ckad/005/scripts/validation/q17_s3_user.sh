#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy orders -n orders -o json 2>/dev/null) || fail "Deployment orders not found in namespace orders"
jq -e 'def eff($c; $s; $k): if ($c|has($k)) then $c[$k] else $s[$k] end;
  .spec.template.spec as $p | ($p.containers[] | select(.name=="orders") | .securityContext // {}) as $c | ($p.securityContext // {}) as $s
  | eff($c; $s; "runAsNonRoot")==true and (eff($c; $s; "runAsUser") // 0) > 0' <<<"$d" >/dev/null \
    || fail "orders must keep runAsNonRoot and run as a non-root user id"

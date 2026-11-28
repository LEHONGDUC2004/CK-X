#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy secure-web -n hardened -o json 2>/dev/null) || fail "Deployment secure-web not found in namespace hardened"
jq -e 'def eff($c; $s; $k): if ($c|has($k)) then $c[$k] else $s[$k] end;
  .spec.template.spec as $p | ($p.containers[] | select(.name=="nginx") | .securityContext // {}) as $c | ($p.securityContext // {}) as $s
  | eff($c; $s; "runAsUser")==101 and eff($c; $s; "runAsGroup")==101 and eff($c; $s; "runAsNonRoot")==true' <<<"$d" >/dev/null || fail "nginx does not run as 101:101 with runAsNonRoot"
c=$(jq -c '.spec.template.spec.containers[] | select(.name=="nginx") | .securityContext // {}' <<<"$d")
jq -e '.readOnlyRootFilesystem==true' <<<"$c" >/dev/null || fail "nginx root filesystem is not read-only"
jq -e '.allowPrivilegeEscalation==false' <<<"$c" >/dev/null || fail "nginx allows privilege escalation"
jq -e '(.capabilities.drop // []) | index("ALL")' <<<"$c" >/dev/null || fail "nginx does not drop ALL capabilities"

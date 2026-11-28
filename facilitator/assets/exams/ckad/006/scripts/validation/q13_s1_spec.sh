#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy shared -n groups -o json 2>/dev/null) || fail "Deployment shared not found in namespace groups"
jq -e 'def eff($c; $s; $k): if ($c|has($k)) then $c[$k] else $s[$k] end;
  .spec.template.spec as $p | ($p.containers[] | select(.name=="app") | .securityContext // {}) as $c | ($p.securityContext // {}) as $s
  | eff($c; $s; "runAsUser")==1000 and eff($c; $s; "runAsGroup")==3000 and (eff($c; $s; "seccompProfile").type=="RuntimeDefault")' <<<"$d" >/dev/null \
    || fail "app does not run as 1000:3000 with seccomp profile RuntimeDefault"
jq -e '.spec.template.spec.securityContext | .fsGroup==2000 and .fsGroupChangePolicy=="OnRootMismatch" and ((.supplementalGroups // [])|index(4000))' <<<"$d" >/dev/null \
    || fail "Pod securityContext is $(jq -c .spec.template.spec.securityContext <<<"$d") (fsGroup, fsGroupChangePolicy, supplementalGroups)"

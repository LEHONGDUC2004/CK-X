#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy writer -n perm3 -o json 2>/dev/null) || fail "Deployment writer not found in namespace perm3"
jq -e '.spec.template.spec.securityContext as $s | ($s.runAsUser // 0)==1000 and ($s.fsGroup == 2000 or any($s.supplementalGroups[]?; . == 2000)) and all(.spec.template.spec.containers[]; (.securityContext.runAsUser // 1000) != 0)' <<<"$d" >/dev/null || fail "writer does not run as 1000 with fsGroup (or a supplemental group) 2000"

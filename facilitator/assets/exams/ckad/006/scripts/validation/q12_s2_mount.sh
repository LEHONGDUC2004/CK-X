#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy app -n appcfg -o json 2>/dev/null) || fail "Deployment app not found in namespace appcfg"
jq -e '.spec.template.spec as $p | [$p.volumes[]? | select(.configMap.name=="app-files") | .name] as $v
  | any($p.containers[] | select(.name=="app") | .volumeMounts[]?; (.mountPath|rtrimstr("/"))=="/etc/app" and (.subPath // "")=="" and (.name as $n | $v | index($n)))' <<<"$d" >/dev/null \
    || fail "ConfigMap app-files is not mounted at /etc/app in container app"

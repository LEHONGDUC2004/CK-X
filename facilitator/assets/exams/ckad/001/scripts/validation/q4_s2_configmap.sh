#!/bin/bash
. "$(dirname "$0")/_lib.sh"
v=$(kubectl get cm formatter-script -n adapter -o json 2>/dev/null | jq -r '.data["formatter.sh"] // empty') || fail "ConfigMap formatter-script not found in namespace adapter"
[[ -n $v && $v == "$(cat /opt/course/4/formatter.sh)" ]] || fail "ConfigMap formatter-script has no key formatter.sh with the content of /opt/course/4/formatter.sh"
n=$(kubectl get pod legacy -n adapter -o json 2>/dev/null | jq '.spec as $s | [$s.volumes[]? | select(.configMap.name=="formatter-script") | .name] as $v
  | [($s.containers[]?, $s.initContainers[]?) | select(.name=="formatter") | .volumeMounts[]? | select((.mountPath|rtrimstr("/"))=="/scripts") | .name as $m | select(any($v[]; .==$m))] | length')
[[ $n -ge 1 ]] || fail "ConfigMap formatter-script is not mounted at /scripts in container formatter"

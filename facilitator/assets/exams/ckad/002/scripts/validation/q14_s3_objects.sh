#!/bin/bash
. "$(dirname "$0")/_lib.sh"
r=$(kubectl get role pod-reader -n reports -o json 2>/dev/null) || fail "Role pod-reader not found in namespace reports"
jq -e '[.rules[] | select((.resources|index("pods")) and ((.apiGroups // [""])|index(""))) | .verbs[]] as $v | all(("get","list","watch"); . as $x | $v | index($x))' <<<"$r" >/dev/null || fail "Role pod-reader does not allow get, list and watch on pods"
b=$(kubectl get rolebinding reporter-pod-reader -n reports -o json 2>/dev/null) || fail "RoleBinding reporter-pod-reader not found in namespace reports"
jq -e '.roleRef.kind=="Role" and .roleRef.name=="pod-reader" and any(.subjects[]?; .kind=="ServiceAccount" and .name=="reporter" and ((.namespace // "reports")=="reports"))' <<<"$b" >/dev/null || fail "RoleBinding reporter-pod-reader does not bind Role pod-reader to ServiceAccount reporter"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for o in clusterrole/ns-reader clusterrolebinding/auditor-ns-reader; do kubectl get $o >/dev/null 2>&1 || fail "$o not found"; done
for o in role/cm-editor rolebinding/auditor-cm-editor; do kubectl get $o -n audit >/dev/null 2>&1 || fail "$o not found in namespace audit"; done
# rules <kind/name> <resource> <sorted verbs JSON> [-n ns]
rules() {
    kubectl get "$1" "${@:4}" -o json | jq -e --arg r "$2" --argjson v "$3" '(.rules|length)>0 and all(.rules[]; .apiGroups==[""]) and ([.rules[].resources[]?]|unique)==[$r] and ([.rules[].verbs[]]|unique)==$v' >/dev/null || fail "$1 must allow exactly $3 on $2"
}
# binding <kind/name> <roleRef kind> <roleRef name> [-n ns]
binding() {
    kubectl get "$1" "${@:4}" -o json | jq -e --arg k "$2" --arg n "$3" '.roleRef.kind==$k and .roleRef.name==$n and (.subjects|length)>0 and all(.subjects[]; .kind=="ServiceAccount" and .name=="auditor" and (.namespace // "audit")=="audit")' >/dev/null || fail "$1 must bind $2 $3 to ServiceAccount audit/auditor only"
}
rules clusterrole/ns-reader namespaces '["get","list","watch"]'
rules role/cm-editor configmaps '["get","list","patch","update"]' -n audit
binding clusterrolebinding/auditor-ns-reader ClusterRole ns-reader
binding rolebinding/auditor-cm-editor Role cm-editor -n audit

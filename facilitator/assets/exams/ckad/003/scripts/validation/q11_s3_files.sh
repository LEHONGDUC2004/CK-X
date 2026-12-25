#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for f in ingress.yaml:networking.k8s.io/v1:Ingress pdb.yaml:policy/v1:PodDisruptionBudget; do
    IFS=: read -r file api kind <<<"$f"
    s=$(kubectl apply --dry-run=server -f /opt/course/11/$file -o jsonpath='{.apiVersion}|{.kind}' 2>/tmp/q11.err) || fail "/opt/course/11/$file is still invalid: $(head -c 150 /tmp/q11.err)"
    [[ $s == "$api|$kind" ]] || fail "/opt/course/11/$file uses $s (expected: $api|$kind)"
done

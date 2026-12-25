#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
f=/home/candidate/subject.yaml
[ -s "$f" ] || fail "missing $f"
grep -qi 'KIND:.*Certificate' "$f" || fail "not the Certificate resource"
grep -qE '^(FIELD|RESOURCE): +subject ' "$f" || fail "not the documentation of the subject field"
grep -q 'subject' "$f" && grep -q 'organizations' "$f" && ok "explain output" || fail "subject field docs not found"

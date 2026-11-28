#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/15/nodeport-error.txt
[[ -s $f ]] || fail "$f does not exist"
grep -q 'exceeded quota' $f && grep -q 'services.nodeports' $f || fail "$f does not hold the quota error for services.nodeports: $(head -c 120 $f)"
kubectl get svc web -n sandbox >/dev/null 2>&1 && fail "Service web exists in namespace sandbox"
exit 0

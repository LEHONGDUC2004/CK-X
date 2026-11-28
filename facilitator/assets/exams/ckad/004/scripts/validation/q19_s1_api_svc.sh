#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get svc blog-api -n blog >/dev/null 2>&1 || fail "Service blog-api not found in namespace blog"
for _ in 1 2 3; do
    r=$(probe curl -s -m 5 http://blog-api.blog:8080/api/posts); rc=$?
    [[ $rc == 2 ]] && fail "check pod could not run"
    [[ $r == blog-api ]] && exit 0; sleep 3
done
fail "http://blog-api.blog:8080/api/posts returns '$r' (expected blog-api)"

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
sha256sum -c --quiet /var/lib/ckx/q8-base.sha256 >/dev/null 2>&1 || fail "Files in /opt/course/8/base were changed (only the prod overlay may be edited)"
kubectl kustomize /opt/course/8/overlays/prod 2>/dev/null | grep -q 'env: prod' || fail "The prod overlay was not changed"
# Live objects must be exactly what the overlay renders (fails while nothing is applied yet)
kubectl diff -k /opt/course/8/overlays/prod >/dev/null 2>&1; rc=$?
[[ $rc -eq 0 ]] || fail "Objects in namespace inv-prod do not match what the prod overlay renders (kubectl diff -k exit $rc)"

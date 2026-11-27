#!/bin/bash
. "$(dirname "$0")/_lib.sh"
sha256sum -c --quiet /var/lib/ckx/q8-base.sha256 >/dev/null 2>&1 || fail "Files in /opt/course/8/base were changed"
[[ -s /opt/course/8/staging/kustomization.yaml ]] || fail "/opt/course/8/staging/kustomization.yaml not found"
kubectl diff -k /opt/course/8/staging >/dev/null 2>&1; rc=$?
[[ $rc -eq 0 ]] || fail "Objects in namespace notes-stg do not match what the staging overlay renders (kubectl diff -k exit $rc)"

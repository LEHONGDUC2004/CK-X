#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for r in deploy/stg-notes svc/stg-notes; do
    kubectl get $r -n notes-stg >/dev/null 2>&1 || fail "$r not found in namespace notes-stg"
done

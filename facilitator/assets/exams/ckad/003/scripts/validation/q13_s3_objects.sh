#!/bin/bash
. "$(dirname "$0")/_lib.sh"
for o in clusterrole/ns-reader clusterrolebinding/auditor-ns-reader; do kubectl get $o >/dev/null 2>&1 || fail "$o not found"; done
for o in role/cm-editor rolebinding/auditor-cm-editor; do kubectl get $o -n audit >/dev/null 2>&1 || fail "$o not found in namespace audit"; done

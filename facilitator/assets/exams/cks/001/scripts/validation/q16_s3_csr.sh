#!/bin/bash
. "$(dirname "$0")/_lib.sh"
j=$(kubectl get csr auditor -o json 2>/dev/null) || fail "CSR auditor not found"
jq -e '.spec.signerName=="kubernetes.io/kube-apiserver-client" and ([.status.conditions[]? | select(.type=="Approved" and .status=="True")] | length > 0) and ((.status.certificate // "") != "")' <<<"$j" >/dev/null \
  || fail "CSR auditor is not an approved kube-apiserver-client request with an issued certificate"
s=$(jq -r '.status.certificate' <<<"$j" | base64 -d | openssl x509 -noout -subject 2>/dev/null)
[[ $s == *"CN = auditor"* || $s == *"CN=auditor"* ]] || fail "certificate subject is '$s'"
exit 0

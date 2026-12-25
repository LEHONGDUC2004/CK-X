#!/bin/bash
. "$(dirname "$0")/_lib.sh"
wait_api || fail "API not ready"
kubectl get validatingadmissionpolicies.v1.admissionregistration.k8s.io -o json 2>/dev/null | ckx_jq -e '.items | length > 0' >/dev/null || fail "no ValidatingAdmissionPolicy (admissionregistration.k8s.io/v1)"
kubectl get validatingadmissionpolicybindings.v1.admissionregistration.k8s.io -o json 2>/dev/null | ckx_jq -e '
  [.items[] | select((.spec.validationActions // []) | index("Deny"))] | length > 0' >/dev/null || fail "no ValidatingAdmissionPolicyBinding with validationActions Deny"
exit 0

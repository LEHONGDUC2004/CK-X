#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=$(kubectl get csr ana -o json 2>/dev/null) || fail "CertificateSigningRequest ana not found"
jq -e '.spec.signerName=="kubernetes.io/kube-apiserver-client" and any(.status.conditions[]?; .type=="Approved") and (.status.certificate // "")!=""' <<<"$c" >/dev/null || fail "CSR ana is not approved and issued by signer kubernetes.io/kube-apiserver-client"
f=/opt/course/11/ana.crt
[[ -s $f ]] || fail "$f does not exist"
[[ $(jq -r .status.certificate <<<"$c" | base64 -d | openssl x509 -noout -fingerprint 2>/dev/null) == "$(openssl x509 -in $f -noout -fingerprint 2>/dev/null)" ]] || fail "$f is not the certificate issued for CSR ana"
s=$(openssl x509 -in $f -noout -subject -nameopt RFC2253 2>/dev/null)
[[ $s == *CN=ana* && $s == *O=dev* ]] || fail "the certificate subject is '$s' (expected CN=ana, O=dev)"

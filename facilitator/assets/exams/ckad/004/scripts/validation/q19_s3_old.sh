#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get ingress blog-old -n blog >/dev/null 2>&1 && fail "Ingress blog-old still exists"
exit 0

#!/bin/bash
. "$(dirname "$0")/_lib.sh"
[[ $(kubectl get tenants.ops.example.com blue -n tenants15 -o jsonpath='{.spec.seats}' 2>/dev/null) == 4 ]] || fail "Tenant blue with 4 seats not found in namespace tenants15"
kubectl get configmap tenant-blue -n tenants15 >/dev/null 2>&1 || fail "the operator did not create ConfigMap tenant-blue"
# a new Tenant proves that the operator did it, not a hand-made ConfigMap
kubectl apply -f - >/dev/null 2>&1 <<'YAML'
apiVersion: ops.example.com/v1
kind: Tenant
metadata: {name: ckx-probe, namespace: tenants15}
spec: {seats: 1}
YAML
ok=
for _ in $(seq 1 10); do kubectl get configmap tenant-ckx-probe -n tenants15 >/dev/null 2>&1 && { ok=1; break; }; sleep 3; done
kubectl delete tenants.ops.example.com/ckx-probe configmap/tenant-ckx-probe -n tenants15 --ignore-not-found --wait=false >/dev/null 2>&1
[[ $ok ]] || fail "the operator does not process new Tenants in namespace tenants15"

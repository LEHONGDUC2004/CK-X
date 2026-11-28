#!/bin/bash
. "$(dirname "$0")/_lib.sh"
c=$(kubectl get crd backups.ops.example.com -o json 2>/dev/null) || fail "CRD backups.ops.example.com not found"
jq -e '.spec.group=="ops.example.com" and .spec.scope=="Namespaced" and .spec.names.kind=="Backup" and .spec.names.plural=="backups" and ((.spec.names.shortNames // [])|index("bk"))' <<<"$c" >/dev/null || fail "CRD names or scope are wrong: $(jq -c '{scope:.spec.scope, names:.spec.names}' <<<"$c")"
jq -e 'any(.spec.versions[]; .name=="v1" and .served and .storage)' <<<"$c" >/dev/null || fail "version v1 is not served and stored"
kubectl wait --for=condition=Established crd/backups.ops.example.com --timeout=30s >/dev/null 2>&1 || fail "CRD is not established"
try() { kubectl apply --dry-run=server -f - >/dev/null 2>&1 <<YAML
apiVersion: ops.example.com/v1
kind: Backup
metadata: {name: ckx-probe, namespace: backups6}
spec: $1
YAML
}
try '{schedule: "0 1 * * *", retentionDays: 5}' || fail "a valid Backup is rejected"
try '{retentionDays: 5}' && fail "a Backup without spec.schedule is accepted (it must be required)"
try '{schedule: "0 1 * * *", retentionDays: 31}' && fail "retentionDays 31 is accepted (allowed range 1-30)"
try '{schedule: "0 1 * * *", retentionDays: 0}' && fail "retentionDays 0 is accepted (allowed range 1-30)"
try '{schedule: "0 1 * * *", retentionDays: "7"}' && fail "a string retentionDays is accepted (it must be an integer)"
exit 0

#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
j=$(kubectl -n drill-cfg get pod web -o json 2>/dev/null) || { echo "ERR: Pod web not found"; exit 1; }
echo "$j" | jq -e "[.spec.containers[0].envFrom[]? | select(.configMapRef.name==\"web-cfg\")] | length == 1" >/dev/null || { echo "ERR: web-cfg not loaded with envFrom"; exit 1; }
echo "$j" | jq -e "[.spec.containers[0].env[]? | select(.name==\"DATABASE_PASSWORD\" and .valueFrom.secretKeyRef.name==\"web-sec\" and .valueFrom.secretKeyRef.key==\"DB_PASS\")] | length == 1" >/dev/null || { echo "ERR: DATABASE_PASSWORD must come from secretKeyRef web-sec/DB_PASS"; exit 1; }
echo "$j" | jq -e "[.spec.containers[0].envFrom[]? | select(.secretRef)] | length == 0" >/dev/null || { echo "ERR: do not load the whole Secret with envFrom"; exit 1; }
e=$(kubectl -n drill-cfg exec web -- printenv MODE DATABASE_PASSWORD 2>/dev/null | tr "\n" " ")
[ "$e" = "prod s3cr3t " ] || { echo "ERR: env inside web is \"$e\""; exit 1; }
echo "OK"; exit 0

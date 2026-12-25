#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get job nightly-report -n reports >/dev/null 2>&1 || fail "Job nightly-report not found in namespace reports"
kubectl wait --for=condition=complete job/nightly-report -n reports --timeout=60s >/dev/null 2>&1 || fail "Job nightly-report did not complete"
[[ $(kubectl get pvc report-data -n reports -o jsonpath='{.status.phase}') == Bound ]] || fail "PVC report-data is not Bound"
v=$(kubectl get job nightly-report -n reports -o json | jq -r '.spec.template.spec.volumes[]? | select(.persistentVolumeClaim.claimName=="report-data") | .name')
[[ -n $v ]] || fail "Job nightly-report does not use PVC report-data"
# read the report from the claim itself, the Job does not have to print it
p="ckx-read-$$-$RANDOM"
kubectl apply -f - >/dev/null 2>&1 <<YAML
apiVersion: v1
kind: Pod
metadata: {name: $p, namespace: reports}
spec:
  restartPolicy: Never
  volumes: [{name: r, persistentVolumeClaim: {claimName: report-data}}]
  containers:
  - name: r
    image: busybox:1.36
    command: ["find", "/r", "-name", "report.txt", "-exec", "cat", "{}", "+"]
    volumeMounts: [{name: r, mountPath: /r, readOnly: true}]
YAML
kubectl wait pod "$p" -n reports --for=jsonpath='{.status.phase}'=Succeeded --timeout=90s >/dev/null 2>&1
out=$(kubectl logs "$p" -n reports 2>/dev/null)
kubectl delete pod "$p" -n reports --ignore-not-found --wait=false >/dev/null 2>&1
grep -q 'report for abc123' <<<"$out" || fail "PVC report-data holds no report.txt with the token"

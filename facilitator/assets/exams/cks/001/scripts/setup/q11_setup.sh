#!/bin/bash
# Q11: audit logging on cluster2 (Metadata for Secrets), then an incident: SA ops:metrics-sync reads Secret prod-db in finance.
# Decoys: other SAs read other Secrets / the same name in another namespace / get a 403.
CP=cluster2-control-plane
LOG=/var/log/kubernetes/audit/audit.log
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
wait_api

if ! node-exec $CP 'grep -q -- --audit-policy-file /etc/kubernetes/manifests/kube-apiserver.yaml'; then
  tmp=$(mktemp)
  node-exec $CP 'cat /etc/kubernetes/manifests/kube-apiserver.yaml' > "$tmp" || exit 1
  yq -i '.spec.containers[0].command += ["--audit-policy-file=/etc/kubernetes/audit/policy.yaml","--audit-log-path=/var/log/kubernetes/audit/audit.log","--audit-log-maxage=3"]
    | .spec.containers[0].volumeMounts += [{"name":"audit-policy","mountPath":"/etc/kubernetes/audit","readOnly":true},{"name":"audit-log","mountPath":"/var/log/kubernetes/audit"}]
    | .spec.volumes += [{"name":"audit-policy","hostPath":{"path":"/etc/kubernetes/audit","type":"DirectoryOrCreate"}},{"name":"audit-log","hostPath":{"path":"/var/log/kubernetes/audit","type":"DirectoryOrCreate"}}]' "$tmp" || exit 1
  b64=$(base64 < "$tmp" | tr -d '\n')
  node-exec $CP <<EOF || exit 1
mkdir -p /etc/kubernetes/audit /var/log/kubernetes/audit
cat > /etc/kubernetes/audit/policy.yaml <<'POLICY'
apiVersion: audit.k8s.io/v1
kind: Policy
omitStages: ["RequestReceived"]
rules:
- level: Metadata
  resources:
  - group: ""
    resources: ["secrets"]
- level: None
POLICY
echo $b64 | base64 -d > /tmp/kas-new.yaml
mv /tmp/kas-new.yaml /etc/kubernetes/manifests/kube-apiserver.yaml
EOF
  rm -f "$tmp"
  for i in $(seq 1 60); do node-exec $CP "test -e $LOG" && break; sleep 3; done
  sleep 10
  wait_api || exit 1
fi

for n in finance staging ops; do kubectl delete namespace $n --ignore-not-found --wait=true >/dev/null 2>&1; done
for n in finance staging ops; do kubectl create namespace $n >/dev/null; done
for sa in metrics-sync report-gen ledger-sync intern; do kubectl -n ops create serviceaccount $sa >/dev/null; done
kubectl -n finance create secret generic prod-db --from-literal=password=s3cr3t >/dev/null
kubectl -n finance create secret generic prod-cache --from-literal=password=c4che >/dev/null
kubectl -n staging create secret generic prod-db --from-literal=password=st4ging >/dev/null
for ns in finance staging; do
  kubectl -n $ns create role secret-reader --verb=get --resource=secrets >/dev/null
done
kubectl -n finance create rolebinding metrics-sync-read --role=secret-reader --serviceaccount=ops:metrics-sync >/dev/null
kubectl -n finance create rolebinding report-gen-read --role=secret-reader --serviceaccount=ops:report-gen >/dev/null
kubectl -n staging create rolebinding ledger-sync-read --role=secret-reader --serviceaccount=ops:ledger-sync >/dev/null

rm -rf /opt/course/11; mkdir -p /opt/course/11
# fresh log: only the incident below is in it
node-exec $CP ": > $LOG"
server=$(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}')
rd(){ t=$(kubectl -n ops create token "$1" --duration=2h); curl -sk -o /dev/null -H "Authorization: Bearer $t" "$server/api/v1/namespaces/$2/secrets/$3"; }
rd report-gen finance prod-cache
rd ledger-sync staging prod-db
rd intern finance prod-db
rd metrics-sync finance prod-db
rd report-gen finance prod-cache
sleep 2
exit 0

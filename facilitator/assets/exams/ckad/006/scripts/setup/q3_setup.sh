#!/bin/bash
# Q3: the smaller PV is the slow one, so a claim without a selector binds to pv-slow.
kubectl delete namespace fastdata --ignore-not-found --wait=true >/dev/null 2>&1
kubectl delete pv pv-fast pv-slow --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace fastdata >/dev/null
for pv in fast:300Mi slow:150Mi; do
kubectl apply -f - >/dev/null <<YAML
apiVersion: v1
kind: PersistentVolume
metadata:
  name: pv-${pv%%:*}
  labels: {tier: ${pv%%:*}}
spec:
  capacity: {storage: ${pv#*:}}
  accessModes: [ReadWriteOnce]
  persistentVolumeReclaimPolicy: Delete
  storageClassName: manual
  hostPath: {path: /tmp/ckx-pv-${pv%%:*}, type: DirectoryOrCreate}
YAML
done
exit 0

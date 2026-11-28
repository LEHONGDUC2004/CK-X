#!/bin/bash
# Q13: archive-pv was bound to old-claim, which is deleted, so the PV is Released.
kubectl delete namespace archive13 --ignore-not-found --wait=true >/dev/null 2>&1
kubectl delete pv archive-pv --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace archive13 >/dev/null
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: PersistentVolume
metadata: {name: archive-pv}
spec:
  capacity: {storage: 1Gi}
  accessModes: [ReadWriteOnce]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: manual
  hostPath: {path: /tmp/ckx-archive, type: DirectoryOrCreate}
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: old-claim, namespace: archive13}
spec:
  accessModes: [ReadWriteOnce]
  storageClassName: manual
  resources: {requests: {storage: 1Gi}}
YAML
for _ in $(seq 1 20); do [ "$(kubectl get pvc old-claim -n archive13 -o jsonpath='{.status.phase}')" = Bound ] && break; sleep 2; done
kubectl delete pvc old-claim -n archive13 --wait=true >/dev/null
mkdir -p /var/lib/ckx && kubectl get pv archive-pv -o jsonpath='{.metadata.uid}' > /var/lib/ckx/q13.uid
exit 0

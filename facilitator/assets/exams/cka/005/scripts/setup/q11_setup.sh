#!/bin/bash
kubectl delete namespace prod11 other11 --ignore-not-found --wait=true >/dev/null 2>&1
for ns in prod11 other11; do kubectl create namespace $ns >/dev/null; done
for _n in prod11 other11; do for _ in $(seq 1 30); do kubectl -n $_n get serviceaccount default >/dev/null 2>&1 && break; sleep 1; done; done  # ckx-wait-sa: bare Pods need the default ServiceAccount
mk() { # mk NS POD CLAIM...
    v=""; m=""; for c in "${@:3}"; do
        kubectl -n $1 apply -f - >/dev/null <<YAML
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: $c}
spec: {accessModes: [ReadWriteOnce], storageClassName: standard, resources: {requests: {storage: 16Mi}}}
YAML
        v="$v{\"name\":\"$c\",\"persistentVolumeClaim\":{\"claimName\":\"$c\"}},"; m="$m{\"name\":\"$c\",\"mountPath\":\"/$c\"},"
    done
    kubectl -n $1 run $2 --image=busybox:1.36 --overrides="{\"spec\":{\"volumes\":[${v%,}],\"containers\":[{\"name\":\"c\",\"image\":\"busybox:1.36\",\"command\":[\"sh\",\"-c\",\"exec sleep 86400\"],\"volumeMounts\":[${m%,}]}]}}" >/dev/null
}
mk prod11 app orders invoices
mk other11 app scratch
kubectl -n prod11 wait --for=condition=Ready pod/app --timeout=120s >/dev/null 2>&1
kubectl -n other11 wait --for=condition=Ready pod/app --timeout=120s >/dev/null 2>&1
exit 0

#!/bin/bash
# Q10: data-a/cruncher holds ~60MB; ops-x/bigjob holds more but its namespace is not team=data.
for ns in data-a data-b ops-x; do kubectl delete namespace $ns --ignore-not-found --wait=true >/dev/null 2>&1; kubectl create namespace $ns >/dev/null; done
kubectl label namespace data-a data-b team=data >/dev/null
kubectl label namespace ops-x team=ops >/dev/null
rm -rf /opt/course/10 && mkdir -p /opt/course/10
hog() { echo "x=\$(head -c $1 /dev/zero | tr '\\\\0' a); i=0; while true; do i=\$((i+1)); echo processed batch \$i; sleep 5; done"; }
pod() { # pod NS NAME BYTES
kubectl apply -f - >/dev/null <<YAML
apiVersion: v1
kind: Pod
metadata: {name: $2, namespace: $1}
spec:
  containers:
  - name: sidecar
    image: busybox:1.36
    command: ["sh", "-c", "echo sidecar up; exec sleep 86400"]
  - name: worker
    image: busybox:1.36
    command: ["sh", "-c", "$(hog $3)"]
YAML
}
pod data-a ingest 2000000
pod data-a cruncher 60000000
pod data-b loader 25000000
pod ops-x bigjob 120000000
exit 0

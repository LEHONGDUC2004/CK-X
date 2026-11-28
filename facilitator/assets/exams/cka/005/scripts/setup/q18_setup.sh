#!/bin/bash
# Q18: a static Pod hidden behind a harmless file name.
node-exec cluster3-control-plane <<'NODE'
mkdir -p /opt/cka /var/lib/ckx; rm -f /opt/cka/sleeper.txt
cat > /etc/kubernetes/manifests/maintenance.yaml <<'YAML'
apiVersion: v1
kind: Pod
metadata: {name: housekeeping, namespace: kube-system}
spec:
  containers: [{name: worker, image: busybox:1.36, command: ["sleep", "4242"]}]
YAML
for i in $(seq 1 40); do c=$(crictl ps --name worker --state running -q | head -1); [ -n "$c" ] && break; sleep 2; done
echo "$c" > /var/lib/ckx/q18.id
NODE
exit 0

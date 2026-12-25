#!/bin/bash
# Q5: seccomp profile lies on cluster1-worker in /opt/course/5, not installed in the kubelet seccomp dir.
kubectl delete namespace seccomp --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace seccomp >/dev/null
node-exec cluster1-worker <<'NODE' || exit 1
rm -rf /var/lib/kubelet/seccomp /opt/course/5
mkdir -p /opt/course/5
cat > /opt/course/5/deny-chmod.json <<'JSON'
{
  "defaultAction": "SCMP_ACT_ALLOW",
  "syscalls": [
    {
      "names": ["chmod", "fchmod", "fchmodat", "fchmodat2"],
      "action": "SCMP_ACT_ERRNO",
      "errnoRet": 1
    }
  ]
}
JSON
NODE
exit 0

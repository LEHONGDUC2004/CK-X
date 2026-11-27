#!/bin/bash
# Q4: legacy app writes key=value logs to a file; candidate adds a JSON adapter.
kubectl delete namespace adapter --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace adapter >/dev/null
rm -rf /opt/course/4 && mkdir -p /opt/course/4
cat > /opt/course/4/formatter.sh <<'SCRIPT'
#!/bin/sh
# Turns "ts=1700000000 level=info msg=tick" into {"ts":1700000000,"level":"info","msg":"tick"}
tail -F /var/log/legacy/app.log | while read -r ts level msg; do
  echo "{\"ts\":${ts#ts=},\"level\":\"${level#level=}\",\"msg\":\"${msg#msg=}\"}"
done
SCRIPT
kubectl apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: legacy
  namespace: adapter
  labels: {app: legacy}
spec:
  containers:
  - name: app
    image: busybox:1.36
    command: ["sh", "-c", "mkdir -p /var/log/legacy; while true; do echo \"ts=$(date +%s) level=info msg=tick\" >> /var/log/legacy/app.log; sleep 2; done"]
YAML
exit 0

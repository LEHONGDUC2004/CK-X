#!/bin/bash
# Q12: three config files on the server; Deployment app without config.
kubectl delete namespace appcfg --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace appcfg >/dev/null
rm -rf /opt/course/12 && mkdir -p /opt/course/12/conf
printf 'port=8080\nworkers=4\n' > /opt/course/12/conf/app.properties
printf 'level=info\n' > /opt/course/12/conf/logging.properties
printf '{"beta": false}\n' > /opt/course/12/conf/features.json
kubectl -n appcfg create deployment app --image=busybox:1.36 -- sh -c 'exec sleep 86400' >/dev/null
kubectl -n appcfg patch deploy app --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/name","value":"app"}]' >/dev/null
exit 0

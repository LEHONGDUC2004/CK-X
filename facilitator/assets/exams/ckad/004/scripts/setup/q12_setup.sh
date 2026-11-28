#!/bin/bash
# Q12: nginx gateway with default config; config and env files on the server.
kubectl delete namespace gateway --ignore-not-found --wait=true >/dev/null 2>&1
kubectl create namespace gateway >/dev/null
rm -rf /opt/course/12 && mkdir -p /opt/course/12
cat > /opt/course/12/default.conf <<'CONF'
server {
    listen 80;
    location / {
        return 200 "gateway v2\n";
    }
}
CONF
printf 'APP_ENV=production\nAPI_TOKEN=tok-8812\n' > /opt/course/12/app.env
kubectl -n gateway create deployment gateway --image=nginx:1.25-alpine >/dev/null
exit 0

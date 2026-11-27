#!/bin/bash
# Q1: Dockerfile that does not build (COPY source path is wrong).
docker rm -f inventory >/dev/null 2>&1
docker rmi -f inventory-api:1.0 >/dev/null 2>&1
rm -rf /opt/course/1 && mkdir -p /opt/course/1/inventory/html
echo 'inventory api v1' > /opt/course/1/inventory/html/index.html
cat > /opt/course/1/inventory/Dockerfile <<'DOCKERFILE'
FROM nginx:1.25-alpine
COPY site/index.html /usr/share/nginx/html/index.html
EXPOSE 80
DOCKERFILE
docker pull -q nginx:1.25-alpine >/dev/null 2>&1 || true
exit 0

#!/bin/bash
# Q1: Dockerfile with a build argument; build two tags, save both, run a container.
docker rm -f report-gen >/dev/null 2>&1
docker rmi -f report-gen:2.1 report-gen:latest >/dev/null 2>&1
rm -rf /opt/course/1 && mkdir -p /opt/course/1/image
cat > /opt/course/1/image/Dockerfile <<'DOCKERFILE'
FROM busybox:1.36
ARG VERSION=dev
LABEL org.opencontainers.image.version=$VERSION
ENV APP_VERSION=$VERSION
CMD ["sh", "-c", "while true; do echo report-gen $APP_VERSION; sleep 5; done"]
DOCKERFILE
docker pull -q busybox:1.36 >/dev/null 2>&1 || true
exit 0

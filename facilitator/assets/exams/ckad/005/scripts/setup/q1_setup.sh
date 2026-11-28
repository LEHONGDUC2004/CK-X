#!/bin/bash
# Q1: multi-stage Dockerfile whose COPY --from names a stage that does not exist.
docker rm -f site >/dev/null 2>&1
docker rmi -f site:3.0 >/dev/null 2>&1
rm -rf /opt/course/1 && mkdir -p /opt/course/1/site
cat > /opt/course/1/site/Dockerfile <<'DOCKER'
FROM busybox:1.36 AS build
WORKDIR /out
RUN echo "site 3.0" > index.html

FROM nginx:1.25-alpine AS final
COPY --from=builder /out/index.html /usr/share/nginx/html/index.html
DOCKER
exit 0

#!/bin/bash
# Q1: Dockerfile to fix, build, save and run with docker on ckad9988.
docker rm -f sun-cipher >/dev/null 2>&1
docker rmi -f sun-cipher:v1 >/dev/null 2>&1
rm -rf /opt/course/1
mkdir -p /opt/course/1/image
cat > /opt/course/1/image/Dockerfile <<'DOCKERFILE'
FROM busybox:1.36
ENV SUN_CIPHER_ID=REPLACE_ME
COPY run.sh /run.sh
CMD ["sh", "/run.sh"]
DOCKERFILE
cat > /opt/course/1/image/run.sh <<'SCRIPT'
#!/bin/sh
while true; do
  echo "sun-cipher id: $SUN_CIPHER_ID"
  sleep 5
done
SCRIPT
docker pull -q busybox:1.36 >/dev/null 2>&1 || true
exit 0

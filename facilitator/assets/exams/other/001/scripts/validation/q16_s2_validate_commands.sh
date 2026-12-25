#!/bin/bash
# Validate script for Question 16, Step 2: the digest is recorded and digest-app was run from it

digest=$(curl -fsSI -m 5 -H 'Accept: application/vnd.docker.distribution.manifest.v2+json, application/vnd.oci.image.manifest.v1+json, application/vnd.docker.distribution.manifest.list.v2+json, application/vnd.oci.image.index.v1+json' \
  http://localhost:5000/v2/secure-app/manifests/v1 2>/dev/null | tr -d '\r' | awk 'tolower($1) == "docker-content-digest:" {print $2}')
if [ -z "$digest" ]; then
  echo "❌ The registry on localhost:5000 has no secure-app:v1"
  exit 1
fi

if ! grep -qF "localhost:5000/secure-app@$digest" /tmp/exam/q16/digest.txt 2>/dev/null; then
  echo "❌ /tmp/exam/q16/digest.txt does not hold localhost:5000/secure-app@$digest"
  exit 1
fi

image=$(docker inspect --format='{{.Config.Image}}' digest-app 2>/dev/null)
if [[ "${image/secure-app:v1@/secure-app@}" != "localhost:5000/secure-app@$digest" ]]; then
  echo "❌ Container 'digest-app' was not run from the digest reference (image: '$image')"
  exit 1
fi

if ! docker logs digest-app 2>&1 | grep -q "secure app"; then
  echo "❌ 'digest-app' does not run the image built from /tmp/exam/q16/secure-app"
  exit 1
fi

echo "✅ Digest recorded and digest-app runs from it"
exit 0

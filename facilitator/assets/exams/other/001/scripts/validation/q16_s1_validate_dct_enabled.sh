#!/bin/bash
# Validate script for Question 16, Step 1: the image is in the local registry

if curl -fsSI -m 5 -H 'Accept: application/vnd.docker.distribution.manifest.v2+json, application/vnd.oci.image.manifest.v1+json, application/vnd.docker.distribution.manifest.list.v2+json, application/vnd.oci.image.index.v1+json' \
     http://localhost:5000/v2/secure-app/manifests/v1 > /dev/null 2>&1; then
  echo "✅ localhost:5000/secure-app:v1 is in the registry"
  exit 0
fi

echo "❌ The registry on localhost:5000 has no secure-app:v1"
exit 1

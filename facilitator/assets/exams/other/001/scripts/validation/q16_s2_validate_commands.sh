#!/bin/bash
# Validate script for Question 16, Step 2: the command file pulls, sets a passphrase, builds and pushes to the local registry

F=/tmp/exam/q16/dct-commands.sh
if [ ! -f "$F" ]; then
  echo "❌ Command file does not exist at $F"
  exit 1
fi

check() {
  if ! grep -Eq "$1" "$F"; then
    echo "❌ $F is missing: $2"
    exit 1
  fi
}
check '^[^#]*docker (image )?pull .*alpine' 'pulling the signed alpine image (docker pull docker.io/library/alpine:latest)'
check '^[^#]*DOCKER_CONTENT_TRUST_(REPOSITORY|ROOT)_PASSPHRASE=' 'a signing passphrase (DOCKER_CONTENT_TRUST_REPOSITORY_PASSPHRASE=...)'
check '^[^#]*docker (image )?build .*localhost:5000/' 'building an image tagged for the local registry (localhost:5000/...)'
check '^[^#]*docker (image )?push .*localhost:5000/|^[^#]*docker trust sign .*localhost:5000/' 'signing/pushing the image to the local registry (docker push localhost:5000/...)'

echo "✅ Command file enables DCT, pulls alpine, sets a passphrase, builds and pushes to localhost:5000"
exit 0

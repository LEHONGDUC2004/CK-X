#!/bin/bash
. "$(dirname "$0")/_lib.sh"
env=$(docker image inspect sun-cipher:v1 --format '{{range .Config.Env}}{{println .}}{{end}}' 2>/dev/null) || fail "Image sun-cipher:v1 not found"
grep -qx 'SUN_CIPHER_ID=5b9c1065-e39d-4a43-a04a-e59bcea3e03f' <<<"$env" || fail "SUN_CIPHER_ID in image sun-cipher:v1 is wrong: $(grep SUN_CIPHER_ID <<<"$env")"

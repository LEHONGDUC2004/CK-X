#!/bin/bash
# Validate script for Question 11, Step 3: images, port, credentials, network and volume of the resolved compose file

F=/tmp/exam/q11/docker-compose.yml
if [ ! -f "$F" ]; then
  echo "❌ Docker Compose file does not exist at $F"
  exit 1
fi

config=$(docker compose -f "$F" config --format json 2>/dev/null)
if [ -z "$config" ]; then
  echo "❌ $F is not a valid compose file"
  exit 1
fi

check() {
  if ! jq -e "$1" <<< "$config" > /dev/null 2>&1; then
    echo "❌ $2"
    exit 1
  fi
}
check '.services.web.image | sub("^docker\\.io/(library/)?"; "") == "nginx:alpine"' "web does not use nginx:alpine"
check '.services.db.image | sub("^docker\\.io/(library/)?"; "") == "postgres:13"' "db does not use postgres:13"
check 'any(.services.web.ports[]?; (.published | tostring) == "8081" and .target == 80)' "web is not published on host port 8081"
check '.services.db.environment // {} | keys | any(startswith("POSTGRES_PASSWORD"))' "db has no environment variables for its credentials"
check 'any(.services.db.volumes[]?; .type == "volume" and .source != null)' "db does not use a named volume"
# the implicit "default" network only counts when the file customises it
check '.name as $p | .networks as $n | (.services.web.networks // {} | keys) as $web
  | any(.services.db.networks // {} | keys[]; . as $k | any($web[]; . == $k) and ($k != "default" or $n.default.name != ($p + "_default") or ($n.default.driver // null) != null))' "web and db do not share a custom network"

echo "✅ Docker Compose file has correct images, port, credentials, network and volume"
exit 0

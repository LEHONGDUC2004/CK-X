#!/bin/bash
. "$(dirname "$0")/_lib.sh"
d=$(kubectl get deploy migrator -n migrate -o json 2>/dev/null) || fail "Deployment migrator not found in namespace migrate"
jq -e '[.spec.template.spec.initContainers[]?.name]==["wait-db","migrate"]' <<<"$d" >/dev/null || fail "init containers are $(jq -c '[.spec.template.spec.initContainers[]?.name]' <<<"$d") (expected [wait-db, migrate])"
jq -e '.spec.template.spec.initContainers[0] | ((.command//[])+(.args//[])|join(" ")) | test("nslookup|getent|ping|host ") and test("db")' <<<"$d" >/dev/null || fail "init container wait-db does not wait for the name db to resolve"
jq -e '.spec.template.spec | def img(n; i): any((.initContainers[], .containers[]); .name==n and (.image|test("(^|/)" + i + "$"))); img("wait-db";"busybox:1\\.36") and img("migrate";"busybox:1\\.36") and img("web";"nginx:1\\.25-alpine")' <<<"$d" >/dev/null || fail "the images are not busybox:1.36, busybox:1.36 and nginx:1.25-alpine"
jq -e 'any(.spec.template.spec.volumes[]?; .name=="work" and .emptyDir.medium=="Memory" and .emptyDir.sizeLimit=="16Mi")' <<<"$d" >/dev/null || fail "volume work is not an emptyDir in memory limited to 16Mi"
jq -e 'any(.spec.template.spec.containers[]; .name=="web" and any(.volumeMounts[]?; .name=="work" and (.mountPath|rtrimstr("/"))=="/usr/share/nginx/html"))' <<<"$d" >/dev/null || fail "container web does not serve volume work from /usr/share/nginx/html"

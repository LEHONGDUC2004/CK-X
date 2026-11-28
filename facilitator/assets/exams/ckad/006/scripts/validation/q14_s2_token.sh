#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/14/token
[[ -s $f ]] || fail "$f does not exist"
t=$(tr -d ' \n\r' < $f)
c=$(python3 -c 'import sys,json,base64; p=sys.argv[1].split(".")[1]; print(json.dumps(json.loads(base64.urlsafe_b64decode(p+"="*(-len(p)%4)))))' "$t" 2>/dev/null) || fail "$f does not hold a JWT"
jq -e '.sub=="system:serviceaccount:ci:ci-bot"' <<<"$c" >/dev/null || fail "the token belongs to $(jq -r .sub <<<"$c")"
jq -e '(.exp - .iat)==7200' <<<"$c" >/dev/null || fail "the token is valid for $(jq -r '.exp - .iat' <<<"$c")s (expected 2 hours)"
srv=$(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}')
r=$(curl -sk -m 5 -o /dev/null -w '%{http_code}' -H "Authorization: Bearer $t" "$srv/apis/apps/v1/namespaces/ci/deployments")
[[ $r == 200 ]] || fail "listing Deployments in ci with the token returns HTTP $r"

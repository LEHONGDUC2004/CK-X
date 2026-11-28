#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/6/manifest.yaml
[[ -s $f ]] || fail "$f does not exist"
m=$(helm get manifest web -n web-apps 2>/dev/null) || fail "release web not found in namespace web-apps"
diff -B <(printf '%s\n' "$m") "$f" >/dev/null || fail "$f differs from 'helm get manifest web' of the current revision"

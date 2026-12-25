#!/bin/bash
. "$(dirname "$0")/_lib.sh"
f=/opt/course/6/sbom.cdx.json
[[ -s $f ]] || fail "$f missing"
jq -e '.bomFormat=="CycloneDX" and (.components|length>0) and ((.metadata.component.name // "") | test("nginx"))' "$f" >/dev/null 2>&1 \
  || fail "$f is not a CycloneDX SBOM of nginx:1.19"
exit 0

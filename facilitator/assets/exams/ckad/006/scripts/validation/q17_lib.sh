# built: the overlay rendered as a JSON list
built() { kubectl kustomize /opt/course/17/overlays/prod 2>/dev/null | kubectl create --dry-run=client -o json -f - 2>/dev/null | jq -c 'if .kind=="List" then .items else [.] end'; }

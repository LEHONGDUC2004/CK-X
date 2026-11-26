#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
ok(){ echo "OK: $*"; exit 0; }
fail(){ echo "ERR: $*"; exit 1; }
j=$(kubectl -n relative-fawn get deploy wordpress -o json 2>/dev/null) || fail "deployment missing"
n=$(kubectl get node cluster1-worker2 -o json) || fail "node missing"
python3 - "$j" "$n" <<'PY'
import json, sys
def q(v):
    v = str(v)
    units = {"m": 1e-3, "Ki": 1024, "Mi": 1024**2, "Gi": 1024**3, "Ti": 1024**4,
             "k": 1e3, "M": 1e6, "G": 1e9, "T": 1e12}
    for u in sorted(units, key=len, reverse=True):
        if v.endswith(u):
            return float(v[:-len(u)]) * units[u]
    return float(v)
dep, node = json.loads(sys.argv[1]), json.loads(sys.argv[2])
req = dep["spec"]["template"]["spec"]["containers"][0].get("resources", {}).get("requests", {})
alloc = node["status"]["allocatable"]
bad = []
for r in ("cpu", "memory"):
    if r not in req:
        bad.append(f"{r} request missing"); continue
    share = 3 * q(req[r]) / q(alloc[r])
    print(f"{r}: 3 x {req[r]} = {share:.1%} of allocatable {alloc[r]}")
    if not 0.75 <= share <= 0.90:
        bad.append(f"{r} total {share:.1%} not within 75%-90%")
if bad:
    print("ERR: " + "; ".join(bad)); sys.exit(1)
print("OK: fair share with overhead")
PY

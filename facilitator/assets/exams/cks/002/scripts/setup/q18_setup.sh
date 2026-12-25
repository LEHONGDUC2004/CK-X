#!/bin/bash
# Q18: ImagePolicyWebhook backend (static Pod "image-bouncer-webhook") + incomplete config on cluster3-control-plane
NODE=cluster3-control-plane
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }

api_edit() {
  local f=/tmp/ckx-api18-$$.yaml
  CHANGED=0
  node-exec $NODE 'cat /etc/kubernetes/manifests/kube-apiserver.yaml' > "$f" || return 1
  cp "$f" "$f.orig"; yq -i '.' "$f.orig"
  yq -i "$1" "$f" || return 1
  if ! cmp -s "$f" "$f.orig"; then
    local b; b=$(base64 < "$f" | tr -d '\n')
    node-exec $NODE "echo $b | base64 -d > /root/ckx-api-new.yaml && cp /root/ckx-api-new.yaml /etc/kubernetes/manifests/kube-apiserver.yaml"
    CHANGED=1
  fi
  rm -f "$f" "$f.orig"
}

# undo a previous answer: no ImagePolicyWebhook plugin, no admission config flag/mount/volume
wait_api
api_edit '.spec.containers[0].command |= (map(select(test("^--admission-control-config-file") | not)) | map(sub(",ImagePolicyWebhook"; "") | sub("ImagePolicyWebhook,"; ""))) | del(.spec.containers[0].volumeMounts[] | select(.mountPath == "/etc/kubernetes/epconfig")) | del(.spec.volumes[] | select(.hostPath.path == "/etc/kubernetes/epconfig"))'
if [ "$CHANGED" = 1 ]; then sleep 20; wait_api; fi

node-exec $NODE <<'EOF'
set -e
D=/etc/kubernetes/epconfig; B=/opt/image-bouncer
mkdir -p $D $B
grep -q image-bouncer-webhook.local /etc/hosts || echo "127.0.0.1 image-bouncer-webhook.local" >> /etc/hosts
cd $B
if [ ! -f ca.crt ] || [ ! -f server.crt ]; then
  openssl req -x509 -nodes -newkey rsa:2048 -days 365 -subj "/CN=image-bouncer-ca" -keyout ca.key -out ca.crt >/dev/null 2>&1
  openssl req -nodes -newkey rsa:2048 -subj "/CN=image-bouncer-webhook.local" -keyout server.key -out server.csr >/dev/null 2>&1
  printf "subjectAltName=DNS:image-bouncer-webhook.local\n" > san.ext
  openssl x509 -req -in server.csr -CA ca.crt -CAkey ca.key -CAcreateserial -days 365 -extfile san.ext -out server.crt >/dev/null 2>&1
fi
cp ca.crt $D/webhook-ca.crt
cat > $B/bouncer.py <<'PY'
import json, ssl
from http.server import BaseHTTPRequestHandler, HTTPServer

def allowed(image):
    name = image.rsplit("/", 1)[-1]
    if "@" in name:
        return True
    return ":" in name and not name.endswith(":latest")

class H(BaseHTTPRequestHandler):
    def do_POST(self):
        body = json.loads(self.rfile.read(int(self.headers.get("Content-Length", 0))) or b"{}")
        images = [c.get("image", "") for c in body.get("spec", {}).get("containers", [])]
        bad = [i for i in images if not allowed(i)]
        status = {"allowed": not bad}
        if bad:
            status["reason"] = "image-bouncer: images must use an explicit, non-latest tag: " + ", ".join(bad)
        body["status"] = status
        out = json.dumps(body).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(out)))
        self.end_headers()
        self.wfile.write(out)
    def log_message(self, fmt, *args):
        print("image-bouncer:", fmt % args, flush=True)

srv = HTTPServer(("0.0.0.0", 1323), H)
ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
ctx.load_cert_chain("/bouncer/server.crt", "/bouncer/server.key")
srv.socket = ctx.wrap_socket(srv.socket, server_side=True)
print("image-bouncer listening on :1323", flush=True)
srv.serve_forever()
PY
cat > /etc/kubernetes/manifests/image-bouncer-webhook.yaml <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: image-bouncer-webhook
  namespace: kube-system
  labels: {app: image-bouncer-webhook}
spec:
  hostNetwork: true
  priorityClassName: system-node-critical
  containers:
  - name: bouncer
    image: python:3.13-alpine
    command: ["python3", "-u", "/bouncer/bouncer.py"]
    volumeMounts:
    - {name: bouncer, mountPath: /bouncer, readOnly: true}
  volumes:
  - name: bouncer
    hostPath: {path: /opt/image-bouncer, type: Directory}
YAML
cat > $D/admission_configuration.yaml <<'YAML'
apiVersion: apiserver.config.k8s.io/v1
kind: AdmissionConfiguration
plugins:
- name: ImagePolicyWebhook
  configuration:
    imagePolicy:
      kubeConfigFile: /etc/kubernetes/epconfig/kubeconfig.yaml
      allowTTL: 50
      denyTTL: 50
      retryBackoff: 500
      defaultAllow: true
YAML
cat > $D/kubeconfig.yaml <<'YAML'
apiVersion: v1
kind: Config
clusters:
- name: bouncer_webhook
  cluster:
    certificate-authority: /etc/kubernetes/epconfig/webhook-ca.crt
    server: ""
contexts:
- name: bouncer_validator
  context:
    cluster: bouncer_webhook
    user: api-server
current-context: bouncer_validator
preferences: {}
users:
- name: api-server
  user:
    client-certificate: /etc/kubernetes/pki/apiserver.crt
    client-key: /etc/kubernetes/pki/apiserver.key
YAML
EOF
mkdir -p /opt/course/18
cat > /opt/course/18/vulnerable-manifest.yaml <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: vulnerable-pod
  namespace: default
spec:
  containers:
  - name: nginx
    image: nginx:latest
EOF
chown -R candidate: /opt/course/18 2>/dev/null || true
exit 0

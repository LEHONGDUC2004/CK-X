#!/bin/bash
export KUBECONFIG="${KUBECONFIG:-/home/candidate/.kube/kubeconfig}"
retry(){ for i in 1 2 3 4 5; do "$@" && return 0; sleep 5; done; return 1; }
wait_api(){ for i in $(seq 1 80); do kubectl get --raw /readyz >/dev/null 2>&1 && return 0; sleep 3; done; return 1; }
node-exec cluster3-control-plane <<'EOF'
set -e
D=/etc/kubernetes/epconfig; B=/opt/image-bouncer
mkdir -p $D $B
grep -q image-bouncer-webhook.local /etc/hosts || echo "127.0.0.1 image-bouncer-webhook.local" >> /etc/hosts
cd $B
openssl req -x509 -nodes -newkey rsa:2048 -days 365 -subj "/CN=image-bouncer-ca" -keyout ca.key -out ca.crt >/dev/null 2>&1
openssl req -nodes -newkey rsa:2048 -subj "/CN=image-bouncer-webhook.local" -keyout server.key -out server.csr >/dev/null 2>&1
printf "subjectAltName=DNS:image-bouncer-webhook.local\n" > san.ext
openssl x509 -req -in server.csr -CA ca.crt -CAkey ca.key -CAcreateserial -days 365 -extfile san.ext -out server.crt >/dev/null 2>&1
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
cat > /home/candidate/vulnerable-manifest.yaml <<'EOF'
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
chown candidate: /home/candidate/vulnerable-manifest.yaml 2>/dev/null || true
exit 0

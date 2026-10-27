#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"

# Start without a hosts entry (re-runs too).
HOST_RE=${HOST//./\\.}
as_root sed -i "/[[:space:]]$HOST_RE\\([[:space:]]\\|\$\\)/d" /etc/hosts

openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout "$KA_STATE/tls.key" -out "$KA_STATE/tls.crt" \
  -subj "/CN=$HOST" >/dev/null 2>&1
kubectl -n "$NS" create secret tls secure-site-tls \
  --cert="$KA_STATE/tls.crt" --key="$KA_STATE/tls.key" \
  --dry-run=client -o yaml | kubectl apply -f - >/dev/null
rm -f "$KA_STATE/tls.key" "$KA_STATE/tls.crt"

kubectl apply -f - >/dev/null <<YAML
apiVersion: v1
kind: ConfigMap
metadata:
  name: secure-site-nginx
  namespace: $NS
data:
  nginx.conf: |
    events {}
    http {
      server {
        listen 443 ssl;
        server_name $HOST;
        ssl_certificate     /etc/nginx/tls/tls.crt;
        ssl_certificate_key /etc/nginx/tls/tls.key;
        ssl_protocols TLSv1.2 TLSv1.3;
        location / {
          default_type text/plain;
          return 200 "Hello from secure-site\n";
        }
      }
    }
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: secure-site
  namespace: $NS
spec:
  replicas: 1
  selector:
    matchLabels: {app: secure-site}
  template:
    metadata:
      labels: {app: secure-site}
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
        ports:
        - containerPort: 443
        volumeMounts:
        - name: config
          mountPath: /etc/nginx/nginx.conf
          subPath: nginx.conf
        - name: tls
          mountPath: /etc/nginx/tls
          readOnly: true
      volumes:
      - name: config
        configMap:
          name: secure-site-nginx
      - name: tls
        secret:
          secretName: secure-site-tls
---
apiVersion: v1
kind: Service
metadata:
  name: secure-site
  namespace: $NS
spec:
  selector: {app: secure-site}
  ports:
  - port: 443
    targetPort: 443
YAML
# A re-run must also replace Pods that already loaded a TLSv1.3-only config.
kubectl -n "$NS" rollout restart deploy secure-site >/dev/null
wait_deploy "$NS" secure-site

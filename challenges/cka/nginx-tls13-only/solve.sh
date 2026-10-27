#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

# 1. Only TLS 1.3 in the ConfigMap, then new Pods so nginx reads it.
conf="$KA_STATE/nginx.conf"
kubectl -n "$NS" get cm secure-site-nginx -o jsonpath='{.data.nginx\.conf}' > "$conf"
sed -i 's/^\([[:space:]]*\)ssl_protocols[[:space:]].*;/\1ssl_protocols TLSv1.3;/' "$conf"
grep -n ssl_protocols "$conf"
kubectl -n "$NS" create configmap secure-site-nginx --from-file=nginx.conf="$conf" \
  --dry-run=client -o yaml | kubectl apply -f -
rm -f "$conf"
kubectl -n "$NS" rollout restart deploy secure-site
kubectl -n "$NS" rollout status deploy secure-site --timeout=180s

# 2. /etc/hosts entry for the Service ClusterIP.
IP=$(kubectl -n "$NS" get svc secure-site -o jsonpath='{.spec.clusterIP}')
HOST_RE=${HOST//./\\.}
as_root sed -i "/[[:space:]]$HOST_RE\\([[:space:]]\\|\$\\)/d" /etc/hosts
echo "$IP $HOST" | as_root tee -a /etc/hosts >/dev/null

# 3. Wait until TLS 1.3 works and TLS 1.2 is refused (old Pods may take a moment to go away).
for _ in $(seq 1 30); do
  if curl -sk --max-time 5 --tlsv1.3 "https://$HOST/" >/dev/null 2>&1 &&
     ! curl -sk --max-time 5 --tls-max 1.2 "https://$HOST/" >/dev/null 2>&1; then
    echo "TLS 1.3 only: OK"; exit 0
  fi
  sleep 3
done
echo "TLS check did not settle"; exit 1

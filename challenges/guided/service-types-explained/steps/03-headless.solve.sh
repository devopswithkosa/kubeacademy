#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=svc-lab
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: Service
metadata:
  name: web-headless
  namespace: svc-lab
spec:
  clusterIP: None
  selector:
    app: web
  ports:
  - port: 80
YAML

# Wait until DNS returns all three Pod IPs.
for _ in $(seq 1 30); do
  out=$(kubectl -n "$NS" exec client -- nslookup web-headless.svc-lab.svc.cluster.local 2>&1 || true)
  n=0
  for ip in $(kubectl -n "$NS" get pods -l app=web -o jsonpath='{.items[*].status.podIP}'); do
    grep -qwF "$ip" <<<"$out" && n=$((n + 1))
  done
  (( n == 3 )) && exit 0
  sleep 2
done
echo "web-headless DNS never listed all 3 Pod IPs" >&2
exit 1

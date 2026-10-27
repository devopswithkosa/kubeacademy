#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=svc-lab
kubectl -n "$NS" expose deployment web --name=web-clusterip --port=80 \
  --dry-run=client -o yaml | kubectl apply -f -

# Wait until the Service answers from the client Pod.
for _ in $(seq 1 30); do
  kubectl -n "$NS" exec client -- wget -qO- -T 3 http://web-clusterip 2>/dev/null | grep -qi nginx && exit 0
  sleep 2
done
echo "web-clusterip never answered" >&2
exit 1

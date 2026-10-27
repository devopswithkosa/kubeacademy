#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=emptydir-lab
kubectl -n "$NS" exec shared -c web -- sh -c 'echo still-here > /usr/share/nginx/html/marker.txt'
kubectl -n "$NS" exec shared -c web -- nginx -s stop || true
# Wait for kubelet to restart the web container.
for _ in $(seq 1 60); do
  n=$(kubectl -n "$NS" get pod shared -o jsonpath='{.status.containerStatuses[?(@.name=="web")].restartCount}')
  (( ${n:-0} >= 1 )) && break
  sleep 2
done
kubectl -n "$NS" wait --for=condition=Ready pod/shared --timeout=120s

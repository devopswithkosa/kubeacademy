#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=sidecar-lab
for _ in $(seq 1 30); do
  for i in 1 2 3; do
    kubectl -n "$NS" exec deploy/web -c web -- wget -qO- http://localhost/ >/dev/null 2>&1 || true
  done
  sleep 2
  kubectl -n "$NS" logs deploy/web -c log-shipper --tail=200 2>/dev/null | grep -q "GET /" && break
done

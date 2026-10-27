#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=obs-lab
kubectl -n "$NS" set env deployment/worker APP_MODE=batch
wait_deploy "$NS" worker 120s
for _ in $(seq 1 30); do
  kubectl -n "$NS" logs deploy/worker 2>/dev/null | grep -q "running in batch" && break
  sleep 2
done

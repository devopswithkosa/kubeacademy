#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=obs-lab
for _ in $(seq 1 60); do
  kubectl -n "$NS" top pods --sort-by=cpu >/dev/null 2>&1 && break
  sleep 5
done
kubectl -n "$NS" top pods --sort-by=cpu || true
kubectl -n "$NS" scale deployment reporter --replicas=0
for _ in $(seq 1 36); do kubectl top nodes >/dev/null 2>&1 && break; sleep 5; done

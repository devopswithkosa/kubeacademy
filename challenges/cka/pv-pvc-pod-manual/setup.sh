#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"
# Re-runs: nothing from a previous attempt.
kubectl -n "$NS" delete pod "$POD" --ignore-not-found --wait=true >/dev/null
kubectl -n "$NS" delete pvc "$PVC" --ignore-not-found --wait=true >/dev/null
kubectl delete pv "$PV" --ignore-not-found --wait=true >/dev/null
for node in $(kubectl get nodes -o jsonpath='{.items[*].metadata.name}'); do
  on_node "$node" "rm -rf '$HOST_DIR'" >/dev/null 2>&1 || true
done

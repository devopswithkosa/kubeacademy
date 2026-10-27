#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=hpa-lab
kubectl -n "$NS" patch hpa web --type=merge \
  -p '{"spec":{"behavior":{"scaleDown":{"stabilizationWindowSeconds":60}}}}'
kubectl -n "$NS" delete pod load load2 --now --ignore-not-found
kubectl -n "$NS" wait --for=delete pod/load --timeout=60s 2>/dev/null || true

#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"
# Re-runs start empty.
kubectl -n "$NS" delete statefulset "$STS" --ignore-not-found --wait=true >/dev/null
kubectl -n "$NS" delete service "$SVC" --ignore-not-found >/dev/null
kubectl -n "$NS" delete pvc --all --ignore-not-found --wait=false >/dev/null

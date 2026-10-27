#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"
# Re-runs start empty.
kubectl -n "$NS" delete pod "$POD" --ignore-not-found --wait=true >/dev/null
kubectl -n "$NS" delete configmap "$CM" --ignore-not-found >/dev/null
kubectl -n "$NS" delete secret "$SECRET" --ignore-not-found >/dev/null

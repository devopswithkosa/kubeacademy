#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"
kubectl -n "$NS" delete pod "$APP" --ignore-not-found --wait=true >/dev/null

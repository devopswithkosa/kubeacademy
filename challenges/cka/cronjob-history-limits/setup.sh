#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"
# Re-runs start empty.
kubectl -n "$NS" delete cronjob "$CRONJOB" --ignore-not-found >/dev/null
kubectl -n "$NS" delete job --all --ignore-not-found >/dev/null

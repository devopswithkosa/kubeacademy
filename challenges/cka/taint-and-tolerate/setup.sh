#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

WORKER=$(ka_worker)

ensure_ns "$NS"
# Start clean on a re-run: no taint with our key, no Pod yet.
kubectl taint nodes "$WORKER" "$TAINT_KEY-" >/dev/null 2>&1 || true
kubectl -n "$NS" delete pod "$POD" --ignore-not-found >/dev/null

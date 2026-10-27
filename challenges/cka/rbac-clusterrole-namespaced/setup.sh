#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"
# Start clean on a re-run.
kubectl -n "$NS" delete serviceaccount "$SA" --ignore-not-found >/dev/null
kubectl -n "$NS" delete rolebinding "$BINDING" --ignore-not-found >/dev/null
kubectl delete clusterrole "$ROLE" --ignore-not-found >/dev/null

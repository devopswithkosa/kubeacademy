#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n "$NS" patch secret "$SECRET" -p "{\"stringData\":{\"$SKEY\":\"$SVALUE\"}}" >/dev/null
# The kubelet retries on its own; deleting the Pods just makes it immediate.
kubectl -n "$NS" delete pod -l app="$APP" --wait=false >/dev/null
wait_deploy "$NS" "$APP" 180s

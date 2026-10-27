#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

# Request what the app needs; keep a limit (here: twice the request).
kubectl -n "$NS" set resources deployment "$APP" -c app \
  --requests=memory="$MEM_REQ" --limits=memory="$(( ${MEM_REQ%Mi} * 2 ))Mi" >/dev/null
wait_deploy "$NS" "$APP" 180s

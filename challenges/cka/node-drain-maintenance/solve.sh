#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

WORKER=$(ka_worker)
kubectl drain "$WORKER" --ignore-daemonsets --delete-emptydir-data --timeout=180s
wait_deploy "$NS" "$APP" 180s

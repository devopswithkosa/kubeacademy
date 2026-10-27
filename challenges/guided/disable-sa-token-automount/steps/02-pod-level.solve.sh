#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=automount-lab
# Wait until only the new Pods of an app are left (old ones fully terminated).
settle() {
  wait_deploy "$NS" "$1" 120s
  for _ in $(seq 1 45); do
    [[ -z "$(kubectl -n "$NS" get pods -l "app=$1" -o jsonpath="{.items[?(@.metadata.deletionTimestamp)].metadata.name}")" ]] && return 0
    sleep 2
  done
}

kubectl -n "$NS" patch deployment metrics-agent \
  -p '{"spec":{"template":{"spec":{"automountServiceAccountToken":false}}}}'
settle metrics-agent

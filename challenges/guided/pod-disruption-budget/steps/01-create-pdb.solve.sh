#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=pdb-lab
wait_allowed() {
  for _ in $(seq 1 60); do
    [[ "$(kubectl -n "$NS" get pdb web-pdb -o jsonpath="{.status.disruptionsAllowed}" 2>/dev/null)" == "$1" ]] && return 0
    sleep 2
  done
  return 1
}

kubectl -n "$NS" create poddisruptionbudget web-pdb --selector=app=web --min-available=2 \
  --dry-run=client -o yaml | kubectl apply -f -
wait_deploy "$NS" web
wait_allowed 1

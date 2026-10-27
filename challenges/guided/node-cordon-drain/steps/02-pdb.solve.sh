#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=drain-lab
W=$(ka_worker)
kubectl -n "$NS" create poddisruptionbudget web-pdb --selector=app=web --min-available=3 \
  --dry-run=client -o yaml | kubectl apply -f -
for _ in $(seq 1 30); do
  [[ "$(kubectl -n "$NS" get pdb web-pdb -o jsonpath="{.status.disruptionsAllowed}")" == 1 ]] && break
  sleep 2
done

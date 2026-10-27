#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

if [[ "$PDB_FIELD" == minAvailable ]]; then FLAG="--min-available=$PDB_VALUE"; else FLAG="--max-unavailable=$PDB_VALUE"; fi
kubectl -n "$NS" create pdb "$PDB" --selector="app=$APP" "$FLAG" --dry-run=client -o yaml | kubectl apply -f -

for _ in $(seq 1 30); do
  [[ "$(kubectl -n "$NS" get pdb "$PDB" -o jsonpath='{.status.disruptionsAllowed}')" == 1 ]] && break
  sleep 2
done
kubectl -n "$NS" get pdb "$PDB"

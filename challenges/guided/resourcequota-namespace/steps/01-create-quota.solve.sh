#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n quota-lab create quota team-quota \
  --hard=requests.cpu=1,requests.memory=1Gi,limits.cpu=2,limits.memory=2Gi,pods=5
# Wait for the quota controller to compute usage, so admission enforces it.
for _ in $(seq 1 30); do
  [[ -n "$(kubectl -n quota-lab get resourcequota team-quota -o jsonpath='{.status.used.pods}' 2>/dev/null)" ]] && break
  sleep 2
done

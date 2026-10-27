#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n quota-lab scale deployment shop --replicas=6
# The 6th Pod is refused; wait until 5 are ready and the quota shows 5 used.
for _ in $(seq 1 60); do
  ready=$(kubectl -n quota-lab get deploy shop -o jsonpath='{.status.readyReplicas}' 2>/dev/null || true)
  used=$(kubectl -n quota-lab get resourcequota team-quota -o jsonpath='{.status.used.pods}' 2>/dev/null || true)
  [[ "$ready" == 5 && "$used" == 5 ]] && break
  sleep 2
done

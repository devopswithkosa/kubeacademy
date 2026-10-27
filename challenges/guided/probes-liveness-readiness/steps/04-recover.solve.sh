#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n probes-lab rollout undo deployment api
wait_deploy probes-lab api 120s
# Wait for the old ReplicaSet's surplus Pods to be gone and both Pods available.
for _ in $(seq 1 30); do
  [[ "$(kubectl -n probes-lab get deploy api -o jsonpath='{.status.availableReplicas}')" == 2 ]] && exit 0
  sleep 2
done
exit 1

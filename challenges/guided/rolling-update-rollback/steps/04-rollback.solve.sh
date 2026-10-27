#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n rollout-lab rollout undo deployment/web
wait_deploy rollout-lab web 180s
# Wait for the failed Pod to be gone completely.
for _ in $(seq 1 45); do
  kubectl -n rollout-lab get pods -o jsonpath='{.items[*].status.containerStatuses[*].state.waiting.reason}' 2>/dev/null \
    | grep -qE 'ErrImagePull|ImagePullBackOff' || break
  sleep 2
done

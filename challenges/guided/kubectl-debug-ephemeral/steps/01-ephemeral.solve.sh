#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=debug-lab
# Non-interactive variant of: kubectl debug -it app --image=busybox:1.36 --target=app -- sh
kubectl -n "$NS" debug app --image=busybox:1.36 --target=app -- sleep 600
for _ in $(seq 1 30); do
  [[ -n "$(kubectl -n "$NS" get pod app -o jsonpath='{.status.ephemeralContainerStatuses[0].state.running}')" ]] && exit 0
  sleep 2
done

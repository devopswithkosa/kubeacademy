#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=images-lab
kubectl -n "$NS" run never --image=busybox:1.35.0 --image-pull-policy=Never -- sleep 3600
for _ in $(seq 1 30); do
  [[ "$(kubectl -n "$NS" get pod never -o jsonpath='{.status.containerStatuses[0].state.waiting.reason}')" == ErrImageNeverPull ]] && exit 0
  sleep 2
done
echo "Pod never did not reach ErrImageNeverPull" >&2; exit 1

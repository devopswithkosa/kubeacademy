#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n rollout-lab set image deployment/web web=nginx:1.27-alpine-typo
kubectl -n rollout-lab annotate deployment/web kubernetes.io/change-cause="typo release" --overwrite
# Wait until the new Pod fails to pull its image (old Pods keep serving).
for _ in $(seq 1 60); do
  kubectl -n rollout-lab get pods -o jsonpath='{.items[*].status.containerStatuses[*].state.waiting.reason}' 2>/dev/null \
    | grep -qE 'ErrImagePull|ImagePullBackOff|InvalidImageName' && break
  sleep 2
done

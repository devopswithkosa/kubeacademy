#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=nonroot-lab
kubectl -n "$NS" patch deployment web \
  -p '{"spec":{"template":{"spec":{"securityContext":{"runAsNonRoot":true}}}}}'

# Wait for the new Pod to be refused by the kubelet.
for _ in $(seq 1 60); do
  kubectl -n "$NS" get pods -l app=web \
    -o jsonpath='{.items[*].status.containerStatuses[*].state.waiting.reason}' 2>/dev/null |
    grep -q CreateContainerConfigError && exit 0
  sleep 2
done
echo "new Pod never reached CreateContainerConfigError" >&2
exit 1

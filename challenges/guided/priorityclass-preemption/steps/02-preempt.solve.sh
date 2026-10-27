#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=priority-lab
kubectl -n "$NS" patch deployment payments \
  -p '{"spec":{"template":{"spec":{"priorityClassName":"lab-critical"}}}}'
kubectl -n "$NS" rollout status deployment payments --timeout=180s

# One batch Pod was preempted; its replacement stays Pending.
for _ in $(seq 1 30); do
  [[ "$(kubectl -n "$NS" get deploy batch -o jsonpath='{.status.availableReplicas}')" == 1 ]] && exit 0
  sleep 2
done
echo "batch still has more than 1 available replica" >&2
exit 1

#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

WORKER=$(ka_worker)
kubectl cordon "$WORKER"
kubectl -n topology-lab scale deployment web --replicas=6

# Expect 5 Running (3 on the control plane, 2 on the cordoned worker) and 1 Pending.
for _ in $(seq 1 60); do
  live=$(kubectl -n topology-lab get pods -l app=web --no-headers \
           -o custom-columns=D:.metadata.deletionTimestamp,P:.status.phase | awk '$1=="<none>" {print $2}')
  running=$(grep -cx Running <<<"$live" || true)
  pending=$(grep -cx Pending <<<"$live" || true)
  (( running == 5 && pending >= 1 )) && exit 0
  sleep 2
done
echo "expected 5 Running and 1 Pending web Pods" >&2
exit 1

#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n sts-lab scale statefulset web --replicas=3
kubectl -n sts-lab rollout status statefulset web --timeout=180s
kubectl -n sts-lab scale statefulset web --replicas=1

# Scale-down is in reverse order: web-2, then web-1. Wait until only web-0 is left.
for _ in $(seq 1 60); do
  [[ "$(kubectl -n sts-lab get pods -l app=web -o jsonpath='{.items[*].metadata.name}')" == web-0 ]] && exit 0
  sleep 2
done
echo "web-1/web-2 did not go away" >&2
exit 1

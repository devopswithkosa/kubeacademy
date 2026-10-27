#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

# Same as `kubectl exec deploy/slow`, but aimed at the live (non-terminating) fixed Pod.
pod=$(kubectl -n startup-lab get pods -l app=slow --no-headers \
        -o custom-columns=N:.metadata.name,D:.metadata.deletionTimestamp,S:.spec.containers[0].startupProbe.periodSeconds \
      | awk '$2=="<none>" && $3!="<none>" {print $1; exit}')
[[ -n "$pod" ]] || { echo "no fixed Pod found" >&2; exit 1; }
kubectl -n startup-lab exec "$pod" -- rm /usr/share/nginx/html/index.html

# ~15s to detect + 30s boot + startup probe: wait for restart >= 1 and Ready again.
for _ in $(seq 1 75); do
  out=$(kubectl -n startup-lab get pod "$pod" --no-headers \
          -o custom-columns=R:.status.containerStatuses[0].restartCount,READY:.status.containerStatuses[0].ready 2>/dev/null || true)
  awk '$1>=1 && $2=="true" {ok=1} END {exit !ok}' <<<"$out" && exit 0
  sleep 2
done
echo "the Pod did not restart and recover" >&2
exit 1

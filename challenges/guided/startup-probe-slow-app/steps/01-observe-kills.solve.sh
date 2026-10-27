#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

# Nothing to change: wait until liveness has restarted the slow Pod at least once.
for _ in $(seq 1 60); do
  n=$(kubectl -n startup-lab get pods -l app=slow \
        -o jsonpath='{.items[*].status.containerStatuses[0].restartCount}' 2>/dev/null |
      tr ' ' '\n' | sort -n | tail -1)
  [[ -n "$n" ]] && (( n >= 1 )) && exit 0
  sleep 2
done
echo "the slow Pod was never restarted" >&2
exit 1

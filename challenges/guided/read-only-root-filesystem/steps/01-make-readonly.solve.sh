#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=readonly-lab

kubectl -n "$NS" patch deployment web --type=json -p='[
  {"op":"add","path":"/spec/template/spec/containers/0/securityContext",
   "value":{"readOnlyRootFilesystem":true}}]'

# Wait for the new Pod to crash on the read-only filesystem.
for _ in $(seq 1 60); do
  kubectl -n "$NS" get pods -l app=web --no-headers | grep -Eq "CrashLoopBackOff|Error" && exit 0
  kubectl -n "$NS" get pods -l app=web -o jsonpath='{.items[*].status.containerStatuses[*].restartCount}' \
    | grep -Eq "[1-9]" && exit 0
  sleep 2
done
echo "new Pod did not crash" >&2
exit 1

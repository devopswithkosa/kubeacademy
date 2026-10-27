#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

# Make sure the new web-0 gets a creationTimestamp strictly newer than web-1 (1s resolution).
sleep 1
kubectl -n sts-lab delete pod web-0 --wait=true

# The StatefulSet recreates web-0 with the same name and PVC.
for _ in $(seq 1 60); do
  kubectl -n sts-lab get pod web-0 >/dev/null 2>&1 && break
  sleep 2
done
kubectl -n sts-lab wait --for=condition=Ready pod/web-0 --timeout=120s >/dev/null

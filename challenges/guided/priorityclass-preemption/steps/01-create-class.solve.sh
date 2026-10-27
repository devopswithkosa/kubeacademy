#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl create priorityclass lab-critical --value=1000000 --global-default=false \
  --description="Customer-facing services that may preempt batch work" \
  --dry-run=client -o yaml | kubectl apply -f -

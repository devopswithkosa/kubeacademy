#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl create priorityclass lab-batch --value=1000 --preemption-policy=Never --global-default=false \
  --description="Batch work: queued ahead of default Pods, never preempts" \
  --dry-run=client -o yaml | kubectl apply -f -

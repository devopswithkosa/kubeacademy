#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n qos-lab run be --image=nginx:1.27-alpine
for _ in $(seq 1 30); do
  [[ "$(kubectl -n qos-lab get pod be -o jsonpath='{.status.qosClass}' 2>/dev/null)" == BestEffort ]] && break
  sleep 2
done

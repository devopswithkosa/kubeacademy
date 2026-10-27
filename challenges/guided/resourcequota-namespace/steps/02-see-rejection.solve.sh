#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n quota-lab rollout restart deployment shop
for _ in $(seq 1 45); do
  kubectl -n quota-lab get events --field-selector reason=FailedCreate -o jsonpath="{.items[*].message}" 2>/dev/null \
    | grep -Eq "failed quota|exceeded quota|must specify" && break
  sleep 2
done
kubectl -n quota-lab get events --field-selector reason=FailedCreate
